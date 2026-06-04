const { createCoreService } = require('@strapi/strapi').factories;

module.exports = createCoreService('api::rendez-vous.rendez-vous', ({ strapi }) => ({
  async createAppointment({ userAuthId, timeSlotId, docteurId, type, notes }) {
    console.log(`Tentative de réservation: User=${userAuthId}, Docteur=${docteurId}, Slot=${timeSlotId}`);

    // ✅ FIX: Utiliser strapi.db.query (fiable) au lieu de strapi.documents() qui ne populate pas
    // correctement les relations du plugin users-permissions
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: {
        $or: [
          { id: isNaN(userAuthId) ? undefined : parseInt(userAuthId) },
          { documentId: userAuthId }
        ]
      },
      populate: ['patient']
    });

    if (!user) {
      throw new Error('Utilisateur introuvable.');
    }

    // Si user.patient est null, tentative de recherche inversée via la table patient
    let patientProfile = user.patient;
    if (!patientProfile) {
      console.log(`DEBUG: patient non trouvé via populate user, recherche directe pour userId=${user.id}`);
      patientProfile = await strapi.db.query('api::patient.patient').findOne({
        where: { user: user.id },
        populate: ['user']
      });
    }

    if (!patientProfile) {
      throw new Error('Aucun profil patient trouvé pour cet utilisateur. Veuillez compléter votre profil.');
    }

    console.log(`DEBUG: Patient trouvé: id=${patientProfile.id}, documentId=${patientProfile.documentId}`);

    // ✅ FIX: Trouver le docteur via db.query (fiable avec ID numérique ET documentId)
    const docteur = await strapi.db.query('api::docteur.docteur').findOne({
      where: {
        $or: [
          { id: isNaN(docteurId) ? undefined : parseInt(docteurId) },
          { documentId: docteurId }
        ]
      }
    });

    if (!docteur) {
      throw new Error(`Docteur (ID: ${docteurId}) introuvable.`);
    }

    // ✅ FIX: Trouver le créneau via db.query (fiable avec ID numérique ET documentId)
    const slot = await strapi.db.query('api::creneau-horaire.creneau-horaire').findOne({
      where: {
        $or: [
          { id: isNaN(timeSlotId) ? undefined : parseInt(timeSlotId) },
          { documentId: timeSlotId }
        ]
      },
      populate: ['plan_journee']
    });

    if (!slot) throw new Error(`Créneau (ID: ${timeSlotId}) introuvable.`);
    
    // Vérification robuste du statut actif
    const isActif = slot.est_actif !== undefined ? slot.est_actif : slot.isActive;
    if (isActif === false || isActif === 0) {
      throw new Error('Ce créneau est déjà réservé ou désactivé.');
    }

    // Déterminer la date réelle du rendez-vous
    let appointmentDate = new Date().toISOString();
    
    // Si le plan de journée a une date spécifique, on l'utilise
    if (slot.plan_journee && slot.plan_journee.date) {
      appointmentDate = slot.plan_journee.date;
    }

    // ✅ FIX: Créer le rendez-vous via db.query avec IDs numériques (plus fiable que documents API)
    console.log(`DEBUG: Création RDV → patient.id=${patientProfile.id}, docteur.id=${docteur.id}, slot.id=${slot.id}`);

    const rendezVous = await strapi.db.query('api::rendez-vous.rendez-vous').create({
      data: {
        docteur: docteur.id,
        docteur_demande: docteur.id,
        patient: patientProfile.id,
        creneau_horaire: slot.id,
        type: type || 'normal',
        ordonnance: notes || '',
        statut_rendez_vous: 'PENDING',
        date_rendez_vous: appointmentDate,
        publishedAt: new Date()
      }
    });

    // Marquer le créneau comme occupé
    await strapi.db.query('api::creneau-horaire.creneau-horaire').update({
      where: { id: slot.id },
      data: { 
        est_actif: false,
        rendez_vous: rendezVous.id
      }
    });

    console.log(`DEBUG: RDV créé avec succès: id=${rendezVous.id}`);
    return rendezVous;
  },

  async updateAppointment(appointmentId, userAuthId, data) {
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: { id: userAuthId }
    });
    
    if (user.user_role?.toLowerCase() === 'patient') {
      throw new Error('Les patients ne sont pas autorisés à modifier un rendez-vous une fois créé.');
    }

    const appointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: appointmentId }
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    return await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: appointmentId },
      data: {
        type: data.type !== undefined ? data.type : appointment.type,
        ordonnance: data.notes !== undefined ? data.notes : appointment.ordonnance
      },
      populate: ['creneau_horaire', 'patient', 'docteur']
    });
  },

  async cancelAppointment(appointmentId, userAuthId) {
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: { $or: [{ id: userAuthId }, { documentId: userAuthId }] }
    });
    
    if (!user) throw new Error('Utilisateur introuvable.');
    const role = user.user_role?.toLowerCase();
    const isStaff = ['admin', 'doctor', 'receptionist'].includes(role);

    const appointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: appointmentId },
      populate: ['patient', 'creneau_horaire']
    });

    if (!appointment) throw new Error('Rendez-vous introuvable.');

    if (role === 'patient') {
      const patientProfile = await strapi.db.query('api::patient.patient').findOne({
        where: { user: user.id }
      });

      if (!patientProfile || appointment.patient?.id !== patientProfile.id) {
        throw new Error("Vous n'êtes pas autorisé à annuler ce rendez-vous car il ne vous appartient pas.");
      }
      
      // Règle de l'heure pour le patient : dans l'heure qui suit la création
      const createdAt = new Date(appointment.createdAt);
      const now = new Date();
      const diffHours = (now - createdAt) / (1000 * 60 * 60);
      if (diffHours > 1) {
        throw new Error("Le délai d'annulation/modification de 1 heure est dépassé. Veuillez contacter la réception.");
      }
    }

    if (appointment.statut_rendez_vous === 'COMPLETED' || appointment.statut_rendez_vous === 'ACTIVATED') {
      throw new Error('Ce rendez-vous est déjà en cours ou terminé et ne peut plus être annulé.');
    }

    const cancelled = await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: appointmentId },
      data: { statut_rendez_vous: 'CANCELLED' },
      populate: ['creneau_horaire', 'docteur', 'patient']
    });

    if (appointment.creneau_horaire) {
      const slotId = appointment.creneau_horaire.id;
      if (slotId) {
        await strapi.db.query('api::creneau-horaire.creneau-horaire').update({
          where: { id: slotId },
          data: { 
            est_actif: true,
            rendez_vous: null
          }
        });
        console.log(`DEBUG: Slot ID ${slotId} liberated (est_actif=true, rendez_vous=null)`);
      }
    }

    return cancelled;
  },

  async myAppointments(userAuthId) {
    const profile = await strapi.db.query('api::patient.patient').findOne({
      where: {
        user: {
          $or: [
            { id: isNaN(userAuthId) ? undefined : parseInt(userAuthId) },
            { documentId: userAuthId }
          ]
        }
      }
    });

    if (!profile) return [];

    return await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
      filters: { patient: { id: profile.id } },
      populate: {
        docteur: {
          populate: ['user', 'categorie']
        },
        docteur_demande: {
          populate: ['user', 'categorie']
        },
        docteur_assigne: {
          populate: ['user', 'categorie']
        },
        creneau_horaire: true,
        patient: true
      },
      sort: { date_rendez_vous: 'desc' }
    });
  },

  async doctorAppointments(userAuthId) {
    const doctors = await strapi.documents('api::docteur.docteur').findMany({
      filters: {
        user: {
          $or: [
            { id: isNaN(userAuthId) ? undefined : parseInt(userAuthId) },
            { documentId: userAuthId }
          ]
        }
      },
      limit: 1
    });
    const doctor = doctors[0];

    if (!doctor) return [];

    return await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
      filters: { docteur: { id: doctors[0].id } },
      populate: {
        patient: {
          populate: ['user']
        },
        docteur: true,
        creneau_horaire: true
      },
      sort: { date_rendez_vous: 'desc' }
    });
  },

  async confirmAppointment(appointmentId) {
    const appointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: appointmentId }
    });
    if (!appointment) throw new Error('Rendez-vous introuvable.');

    const createdAt = new Date(appointment.createdAt);
    const now = new Date();
    const diffHours = (now - createdAt) / (1000 * 60 * 60);

    if (diffHours < 1) {
      const remainingMinutes = Math.ceil(60 - (diffHours * 60));
      throw new Error(`La confirmation n'est possible qu'après le délai de réflexion du patient (${remainingMinutes} min restantes).`);
    }

    return await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: appointmentId },
      data: { statut_rendez_vous: 'CONFIRMED' },
      populate: ['creneau_horaire', 'docteur', 'patient']
    });
  },

  async completeAppointment(appointmentId) {
    return await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: appointmentId },
      data: { 
        statut_rendez_vous: 'COMPLETED',
        expire_le: new Date()
      },
      populate: ['creneau_horaire', 'docteur', 'patient']
    });
  },

  async activateAppointment(appointmentId) {
    const firebaseService = require('../../../firebase/firebase.service');

    const appointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: appointmentId },
      populate: ['patient', 'docteur', 'docteur_demande', 'docteur_assigne', 'patient.user', 'docteur.user']
    });
    if (!appointment) throw new Error('Rendez-vous introuvable.');

    let finalDoctor = appointment.docteur || appointment.docteur_assigne || appointment.docteur_demande;

    if (!finalDoctor && appointment.creneau_horaire) {
      try {
        const fullSlot = await strapi.db.query('api::creneau-horaire.creneau-horaire').findOne({
          where: { id: appointment.creneau_horaire.id },
          populate: {
            plan_journee: {
              populate: {
                agenda_semaine: {
                  populate: ['docteur']
                }
              }
            }
          }
        });
        const recoveredDoctor = fullSlot?.plan_journee?.agenda_semaine?.docteur;
        if (recoveredDoctor) {
          finalDoctor = await strapi.db.query('api::docteur.docteur').findOne({
            where: { id: recoveredDoctor.id },
            populate: ['user']
          });
        }
      } catch (e) {
        console.error("DEBUG: Erreur lors de la récupération du docteur via créneau_horaire:", e);
      }
    }

    const updateData = { 
      statut_rendez_vous: 'ACTIVATED',
      arrivee_patient: new Date()
    };
    
    if (finalDoctor) {
      updateData.docteur = finalDoctor.id;
    }

    const activated = await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: appointmentId },
      data: updateData,
      populate: ['creneau_horaire', 'docteur', 'patient', 'patient.user', 'docteur.user']
    });

    if (activated && activated.patient && activated.docteur) {
      const patient = activated.patient;
      const docteur = activated.docteur;

      // 1. Gérer le Dossier Médical
      let dossier = await strapi.db.query('api::dossier-medical.dossier-medical').findOne({
        where: { patient: patient.id }
      });

      if (!dossier) {
        await strapi.db.query('api::dossier-medical.dossier-medical').create({
          data: {
            patient: patient.id,
            publishedAt: new Date(),
            historique: "Dossier initialisé lors de la consultation",
            allergies: "Non spécifié"
          }
        });
      }

      // 2. Créer la Consultation Firebase unifiée
      try {
        await firebaseService.createConsultation({
          rendezvousId: appointmentId,
          patientId: patient.id,
          doctorId: docteur.id,
          patientName: patient.nom || patient.user?.username || 'Patient',
          doctorName: docteur.nom || docteur.user?.username || 'Docteur',
          patientUid: patient.firebase_uid || patient.firebaseUid || `user_${patient.id}`,
          doctorUid: docteur.firebase_uid || docteur.firebaseUid || `doctor_${docteur.id}`,
          type: activated.type || 'normal'
        });
        console.log(`DEBUG: Consultation Firebase unifiée créée pour RDV ${appointmentId}`);
      } catch (err) {
        console.error("ERREUR Firebase Consultation unifiée:", err.message);
      }
    } else {
      console.warn(`DEBUG: Impossible de créer la consultation Firebase. Patient: ${!!activated?.patient}, Docteur: ${!!activated?.docteur}`);
    }

    return activated;
  }
}));
