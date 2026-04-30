const { createCoreService } = require('@strapi/strapi').factories;

module.exports = createCoreService('api::appointment.appointment', ({ strapi }) => ({
  async createAppointment({ userAuthId, timeSlotId, DoctorId, type, notes }) {
    console.log(`Tentative de réservation: User=${userAuthId}, Doctor=${DoctorId}, Slot=${timeSlotId}`);

    // 1. Trouver l'utilisateur et son profil patient
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: { $or: [{ id: userAuthId }, { documentId: userAuthId }] },
      populate: ['patient']
    });

    if (!user || !user.patient) {
      throw new Error('Aucun profil patient trouvé pour cet utilisateur. Veuillez compléter votre profil.');
    }

    const profileId = user.patient.id;

    // 2. Trouver le docteur (supporte ID numérique ou DocumentID)
    const doctor = await strapi.db.query('api::doctor.doctor').findOne({
      where: { $or: [{ id: DoctorId }, { documentId: DoctorId }] }
    });
    if (!doctor) {
      throw new Error(`Docteur (ID: ${DoctorId}) introuvable.`);
    }

    // 3. Trouver le créneau
    const slot = await strapi.db.query('api::time-slot.time-slot').findOne({
      where: { $or: [{ id: timeSlotId }, { documentId: timeSlotId }] },
      populate: { dayplan: true }
    });

    if (!slot) throw new Error(`Créneau (ID: ${timeSlotId}) introuvable.`);
    if (!slot.isActive) throw new Error('Ce créneau est déjà réservé ou désactivé.');

    // 4. Créer le rendez-vous
    const appointment = await strapi.entityService.create('api::appointment.appointment', {
      data: {
        doctor: doctor.id,
        requestedDoctor: doctor.id,
        patient: profileId,
        type: type || 'normal',
        notes: notes || '',
        appointmentStatus: 'PENDING',
        appointmentDate: new Date(),
        publishedAt: new Date()
      },
    });

    // 5. Lier le créneau au rendez-vous et le marquer comme occupé
    await strapi.entityService.update('api::time-slot.time-slot', slot.id, {
      data: { 
        isActive: false,
        rendez_vous: appointment.id
      }
    });

    return appointment;
  },

  async updateAppointment(appointmentId, userAuthId, data) {
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });
    if (!profile) throw new Error('Profil patient introuvable.');

    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: ['patient']
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    // SÉCURITÉ : Bloquer si déjà traité par la réceptionniste
    if (appointment.appointmentStatus === 'CONFIRMED' || appointment.appointmentStatus === 'CANCELLED') {
      throw new Error('Ce rendez-vous a été validé ou annulé par la réceptionniste et ne peut plus être modifié.');
    }

    if (appointment.patient?.id !== profile.id) {
      throw new Error('Vous n\'avez pas l\'autorisation de modifier ce rendez-vous.');
    }

    return await strapi.db.query('api::appointment.appointment').update({
      where: { id: appointmentId },
      data: {
        type: data.type !== undefined ? data.type : appointment.type,
        notes: data.notes !== undefined ? data.notes : appointment.notes
      },
      populate: ['time_slot', 'patient', 'doctor']
    });
  },

  async cancelAppointment(appointmentId, userAuthId) {
    // 1. Trouver l'utilisateur et son rôle
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: { $or: [{ id: userAuthId }, { documentId: userAuthId }] }
    });
    
    const isStaff = ['admin', 'doctor', 'receptionist'].includes(user?.user_role?.toLowerCase());

    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: ['patient', 'time_slot']
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    // SÉCURITÉ : Si ce n'est pas un membre du staff, on vérifie que c'est bien son rendez-vous
    if (!isStaff) {
      const profile = await strapi.db.query('api::patient.patient').findOne({
        where: { user: user.id }
      });
      if (!profile || appointment.patient?.id !== profile.id) {
        throw new Error('Vous n\'avez pas l\'autorisation d\'annuler ce rendez-vous.');
      }
    }

    // SÉCURITÉ : Bloquer si déjà traité ou complété (optionnel, mais recommandé)
    if (appointment.appointmentStatus === 'COMPLETED' || appointment.appointmentStatus === 'ACTIVATED') {
      throw new Error('Ce rendez-vous est déjà en cours ou terminé et ne peut plus être annulé.');
    }

    const cancelled = await strapi.db.query('api::appointment.appointment').update({
      where: { id: appointmentId },
      data: { appointmentStatus: 'CANCELLED' },
      populate: ['time_slot', 'doctor', 'patient']
    });

    if (appointment.time_slot?.id) {
      await strapi.db.query('api::time-slot.time-slot').update({
        where: { id: appointment.time_slot.id },
        data: { isActive: true }
      });
    }

    return cancelled;
  },

  async myAppointments(userAuthId) {
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });

    if (!profile) return [];

    return await strapi.entityService.findMany('api::appointment.appointment', {
      filters: { patient: { id: profile.id } },
      populate: {
        doctor: {
          populate: ['user']
        },
        time_slot: true,
        patient: true
      },
      sort: { appointmentDate: 'desc' }
    });
  },

  async doctorAppointments(userAuthId) {
    const doctors = await strapi.entityService.findMany('api::doctor.doctor', {
      filters: { user: { id: userAuthId } },
      limit: 1
    });

    if (!doctors || doctors.length === 0) return [];

    return await strapi.entityService.findMany('api::appointment.appointment', {
      filters: { doctor: { id: doctors[0].id } },
      populate: {
        patient: {
          populate: ['user']
        },
        time_slot: true
      },
      sort: { appointmentDate: 'desc' }
    });
  },

  async confirmAppointment(appointmentId) {
    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId }
    });
    if (!appointment) throw new Error('Rendez-vous introuvable.');

    return await strapi.db.query('api::appointment.appointment').update({
      where: { id: appointmentId },
      data: { appointmentStatus: 'CONFIRMED' },
      populate: ['time_slot', 'doctor', 'patient']
    });
  },

  async activateAppointment(appointmentId) {
    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: ['patient', 'doctor', 'patient.user', 'doctor.user']
    });
    if (!appointment) throw new Error('Rendez-vous introuvable.');

    // 1. Mettre à jour le statut
    const activated = await strapi.db.query('api::appointment.appointment').update({
      where: { id: appointmentId },
      data: { 
        appointmentStatus: 'ACTIVATED',
        patientCheckIn: new Date()
      },
      populate: ['time_slot', 'doctor', 'patient', 'patient.user', 'doctor.user']
    });

    // 2. Gérer le dossier médical automatique
    if (appointment.patient) {
      const patientId = appointment.patient.id;
      const dossier = await strapi.db.query('api::dossier-medical.dossier-medical').findOne({
        where: { patient: patientId }
      });

      if (!dossier) {
        await strapi.db.query('api::dossier-medical.dossier-medical').create({
          data: {
            patient: patientId,
            publishedAt: new Date()
          }
        });
      }
    }

    // On retourne les infos nécessaires pour que le front puisse créer la conversation Firebase
    return activated;
  }
}));
