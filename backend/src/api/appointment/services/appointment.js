'use strict';

module.exports = {
  async createAppointment({ userAuthId, timeSlotId, DoctorId, type, notes }) {
    // 1. Trouver le profil patient associé à l'utilisateur connecté
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });
    if (!profile) throw new Error('Aucun profil patient trouvé pour cet utilisateur.');

    // 2. Vérifier le docteur
    const doctor = await strapi.db.query('api::doctor.doctor').findOne({
      where: { id: DoctorId }
    });
    if (!doctor) throw new Error(`Docteur (ID: ${DoctorId}) introuvable.`);

    // 3. Vérifier et verrouiller le créneau (TimeSlot)
    const slot = await strapi.db.query('api::time-slot.time-slot').findOne({
      where: { id: timeSlotId },
      populate: { dayplan: true }
    });

    if (!slot) throw new Error(`Créneau (ID: ${timeSlotId}) introuvable.`);
    if (!slot.isActive) throw new Error('Ce créneau est déjà réservé ou désactivé.');

    // Vérifier si le jour est fermé
    if (slot.dayplan) {
      const dayPlan = await strapi.db.query('api::dayplan.dayplan').findOne({
        where: { id: slot.dayplan.id }
      });
      if (dayPlan?.dayType === 'Off') {
        throw new Error(`Impossible de réserver : ce jour (${dayPlan.date}) est marqué comme fermé (Off).`);
      }
    }

    // 4. Marquer le créneau comme réservé (transactionnel idéalement)
    const locked = await strapi.db.query('api::time-slot.time-slot').update({
      where: { id: timeSlotId, isActive: true },
      data: { isActive: false }
    });

    if (!locked) throw new Error('Désolé, ce créneau vient d\'être réservé par un autre utilisateur.');

    // 5. Créer le rendez-vous
    const appointment = await strapi.db.query('api::appointment.appointment').create({
      data: {
        time_slot: timeSlotId, // Relation vers TimeSlot
        doctor: DoctorId,
        patient: profile.id,
        type: type || 'normal',
        notes: notes || '',
        appointmentStatus: 'CONFIRMED',
        bookedAt: new Date(),
        publishedAt: new Date()
      },
      populate: ['time_slot', 'doctor', 'patient']
    });

    return appointment;
  },

  async updateAppointment(appointmentId, userAuthId, data) {
    // 1. Vérifier le profil du patient
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });
    if (!profile) throw new Error('Profil patient introuvable.');

    // 2. Vérifier l'existence du rendez-vous et l'appartenance
    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: ['patient']
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    if (appointment.patient?.id !== profile.id) {
      throw new Error('Vous n\'avez pas l\'autorisation de modifier ce rendez-vous.');
    }

    if (appointment.appointmentStatus === 'CANCELLED') {
      throw new Error('Impossible de modifier un rendez-vous déjà annulé.');
    }

    // 3. Mise à jour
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
    // 1. Trouver le profil
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });
    if (!profile) throw new Error('Profil patient introuvable.');

    // 2. Trouver le rendez-vous
    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: ['patient', 'time_slot']
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    if (appointment.patient?.id !== profile.id) {
      throw new Error('Vous n\'avez pas l\'autorisation d\'annuler ce rendez-vous.');
    }

    if (appointment.appointmentStatus === 'CANCELLED') {
      throw new Error('Ce rendez-vous est déjà annulé.');
    }

    // 3. Annuler le rendez-vous
    const cancelled = await strapi.db.query('api::appointment.appointment').update({
      where: { id: appointmentId },
      data: { appointmentStatus: 'CANCELLED' },
      populate: ['time_slot', 'doctor', 'patient']
    });

    // 4. Libérer le créneau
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

    return await strapi.db.query('api::appointment.appointment').findMany({
      where: { patient: profile.id },
      populate: ['doctor', 'time_slot', 'patient'],
      orderBy: { bookedAt: 'desc' }
    });
  }
};
