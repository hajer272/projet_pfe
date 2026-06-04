const firebaseService = require('../../../../firebase/firebase.service');
const { sendEmail } = require('../../../../utils/email');

console.log(" [STRAPI] Fichier lifecycles.js pour APPOINTMENTS détecté et chargé !");

module.exports = {
  async afterCreate(event) {
    const { result } = event;
    console.log("--- DEBUG: Appointment afterCreate ---");
    console.log("Statut reçu :", result.statut_rendez_vous);
    
    // Envoyer un email et une notification push à la création
    await handleNotifications(result.id, result.statut_rendez_vous);

    if (result.statut_rendez_vous === 'CONFIRMED') {
      console.log("Statut est CONFIRMED, appel de handleConfirmed...");
      await handleConfirmed(result.id);
    } else {
      console.log("Statut n'est pas CONFIRMED, arrêt pour Firebase.");
    }
  },

  async beforeUpdate(event) {
    const { where } = event.params;
    // Récupérer le rendez-vous existant pour connaître l'ancien statut
    const existingAppointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where,
      select: ['statut_rendez_vous', 'statut_paiement']
    });
    event.state.previousStatus = existingAppointment ? existingAppointment.statut_rendez_vous : null;
    event.state.previousPaymentStatus = existingAppointment ? existingAppointment.statut_paiement : null;
  },

  async afterUpdate(event) {
    const { result, state } = event;
    console.log("--- DEBUG: Appointment afterUpdate ---");
    console.log("Statut reçu :", result.statut_rendez_vous);
    console.log("Ancien statut :", state.previousStatus);

    // N'envoyer l'email et la notification push que si le statut a changé ou si le paiement a été effectué
    if (result.statut_rendez_vous !== state.previousStatus || result.statut_paiement !== state.previousPaymentStatus) {
      if (result.statut_paiement === 'paid' && state.previousPaymentStatus !== 'paid') {
        await handleNotifications(result.id, 'PAID');
      } else {
        await handleNotifications(result.id, result.statut_rendez_vous);
      }
    }

    if (result.statut_rendez_vous === 'CONFIRMED' && state.previousStatus !== 'CONFIRMED') {
      console.log("Statut passe à CONFIRMED, appel de handleConfirmed...");
      await handleConfirmed(result.id);
    } else if (result.statut_rendez_vous === 'CONFIRMED') {
      console.log("Le statut est toujours CONFIRMED, pas de nouvel appel à handleConfirmed.");
    } else {
      console.log("Statut n'est pas CONFIRMED, arrêt pour Firebase.");
    }
  },
};

async function handleNotifications(appointmentId, status) {
  console.log(`[LIFECYCLE] handleNotifications called for ID: ${appointmentId}, Status: ${status}`);
  try {
    const appointment = await strapi.entityService.findOne('api::rendez-vous.rendez-vous', appointmentId, {
      populate: {
        patient: {
          populate: ['user']
        },
        docteur: {
          populate: ['user']
        },
        docteur_demande: {
          populate: ['user']
        },
        docteur_assigne: {
          populate: ['user']
        },
        creneau_horaire: {
          populate: {
            plan_journee: {
              populate: {
                agenda_semaine: {
                  populate: ['docteur']
                }
              }
            }
          }
        }
      },
    });

    if (!appointment || !appointment.patient) {
      console.log("[LIFECYCLE] Aucun patient trouvé pour le rendez-vous", appointmentId);
      return;
    }

    const patient = appointment.patient;
    const email = patient.user && patient.user.email ? patient.user.email : null;
    const fcmToken = patient.fcmToken;

    console.log(`[LIFECYCLE] Destinataire trouvé: ${email || 'Pas d\'email'}, Token FCM: ${fcmToken || 'Pas de token'}`);

    if (!email && !fcmToken) {
      console.log("[LIFECYCLE] Ni email ni token FCM trouvés pour le patient");
      return;
    }

    let subject = "Mise à jour de votre rendez-vous";
    let text = `Votre rendez-vous est maintenant au statut : ${status}`;

    // Formatage de la date réelle du RDV (celle de l'agenda)
    const realDate = appointment.date_rendez_vous || appointment.appointmentDate;
    const dateObj = realDate ? new Date(realDate) : new Date();
    
    const dateRdv = dateObj.toLocaleDateString('fr-FR', { 
      weekday: 'long', 
      day: 'numeric', 
      month: 'long', 
      year: 'numeric' 
    }) + " à " + dateObj.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' });

    // Recherche ultra-poussée du nom du docteur
    let doctorName = "votre médecin";
    const docBase = appointment.docteur || appointment.docteur_demande || appointment.docteur_assigne;
    const docFromSlot = appointment.creneau_horaire?.plan_journee?.agenda_semaine?.docteur;
    
    const mainDoc = docBase || docFromSlot;
    
    if (mainDoc) {
      doctorName = mainDoc.nom || (mainDoc.user ? (mainDoc.user.nom || mainDoc.user.username) : null) || "votre médecin";
    }

    console.log(`[LIFECYCLE] Préparation email pour status: ${status}, Docteur: ${doctorName}, Date: ${dateRdv}`);

    switch(status) {
      case 'PENDING':
        subject = "Demande de rendez-vous reçue";
        text = `Bonjour,\n\nVotre demande de rendez-vous pour le ${dateRdv} avec le Dr. ${doctorName} a bien été prise en compte et est en attente de confirmation.\n\nCordialement,`;
        break;
      case 'CONFIRMED':
        subject = "Rendez-vous Confirmé ✅";
        text = `Votre rendez-vous du ${dateRdv} avec le Dr. ${doctorName} est confirmé.`;
        break;
      case 'CANCELLED':
        subject = "Rendez-vous Annulé ❌";
        text = `Votre rendez-vous du ${dateRdv} avec le Dr. ${doctorName} a été annulé.`;
        break;
      case 'REASSIGNED':
        subject = "Rendez-vous Modifié 🔄";
        text = `Votre rendez-vous du ${dateRdv} a été réassigné au Dr. ${doctorName}.`;
        break;
      case 'ACTIVATED':
        subject = "Consultation Activée 🩺";
        text = `Bonjour,\n\nVotre consultation avec le Dr. ${doctorName} est maintenant activée. Vous pouvez commencer la session de chat.\n\nCordialement,`;
        break;
      case 'PAID':
        subject = "Paiement Confirmé 💳";
        text = `Bonjour,\n\nNous vous confirmons la réception de votre paiement pour votre rendez-vous du ${dateRdv} avec le Dr. ${doctorName}.\n\nMerci de votre confiance.`;
        break;
      case 'COMPLETED':
        subject = "Consultation Terminée 🩺";
        text = `Votre consultation du ${dateRdv} avec le Dr. ${doctorName} est terminée.`;
        break;
    }

    // 1. Envoi de l'Email
    if (email) {
      console.log(`[LIFECYCLE] Tentative d'envoi d'email à ${email} (Non-bloquant)...`);
      sendEmail(email, subject, text)
        .then(() => {
          console.log(`[LIFECYCLE] Email envoyé avec succès !`);
        })
        .catch((err) => {
          console.error(`[LIFECYCLE] Erreur d'envoi de l'email:`, err.message);
        });
    }

    // 2. Envoi de la Notification Push (FCM)
    if (fcmToken) {
      await firebaseService.sendPushNotification(fcmToken, subject, text, {
        appointmentId: String(appointmentId),
        status: status,
        type: 'APPOINTMENT_UPDATE'
      });
      console.log(`[LIFECYCLE] Push Notification envoyée.`);
    }

  } catch (err) {
    console.error("[LIFECYCLE] Erreur FATALE dans handleNotifications:", err);
  }
}

async function handleConfirmed(appointmentId) {
  try {
    const appointment = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: appointmentId },
      populate: {
        patient: {
          populate: ['user']
        },
        docteur: true
      },
    });

    if (!appointment) return;

    const { patient, docteur, type } = appointment;
    if (!patient || !docteur) return;

    // 3. Créer la Consultation Firebase unifiée
    await firebaseService.createConsultation({
      rendezvousId: appointmentId,
      patientId: patient.id,
      doctorId: docteur.id,
      patientName: patient.nom || patient.user?.username || 'Patient',
      doctorName: docteur.nom || docteur.user?.username || 'Docteur',
      patientUid: patient.firebaseUid || patient.firebase_uid || `user_${patient.id}`,
      doctorUid: docteur.firebaseUid || docteur.firebase_uid || `doctor_${docteur.id}`,
      type: type,
    });
    console.log(`Consultation Firebase unifiée créée pour le rendez-vous ${appointmentId}`);

    console.log(`Synchronisation Firebase réussie pour l'appointment ${appointmentId}`);
  } catch (err) {
    console.error(`Erreur Firebase :`, err.message);
  }
}
