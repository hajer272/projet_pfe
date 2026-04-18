const firebaseService = require('../../../../firebase/firebase.service');

console.log("🚀 [STRAPI] Fichier lifecycles.js pour APPOINTMENTS détecté et chargé !");

module.exports = {
  async afterCreate({ result }) {
    console.log("--- DEBUG: Appointment afterCreate ---");
    console.log("Statut reçu :", result.appointmentStatus);
    if (result.appointmentStatus === 'CONFIRMED') {
      console.log("Statut est CONFIRMED, appel de handleConfirmed...");
      await handleConfirmed(result.id);
    } else {
      console.log("Statut n'est pas CONFIRMED, arrêt.");
    }
  },

  async afterUpdate({ result }) {
    console.log("--- DEBUG: Appointment afterUpdate ---");
    console.log("Statut reçu :", result.appointmentStatus);
    if (result.appointmentStatus === 'CONFIRMED') {
      console.log("Statut est CONFIRMED, appel de handleConfirmed...");
      await handleConfirmed(result.id);
    } else {
      console.log("Statut n'est pas CONFIRMED, arrêt.");
    }
  },
};

async function handleConfirmed(appointmentId) {
  try {
    const appointment = await strapi.db.query('api::appointment.appointment').findOne({
      where: { id: appointmentId },
      populate: {
        patient: true,
        doctor: true,
      },
    });

    if (!appointment) return;

    const { patient, doctor, type } = appointment;
    if (!patient || !doctor) return;

    // 3. Créer la Consultation dans Firestore
    await firebaseService.createConsultation({
      rendezvousId: appointmentId,
      patientId: patient.id,
      doctorId: doctor.id,
      patientName: patient.nom || patient.username,
      type: type,
    });
    console.log(`Consultation Firestore créée pour le rendez-vous ${appointmentId}`);

    // 4. Créer la Conversation (Chat) dans Firestore
    await firebaseService.createConversation({
      rendezvousId: appointmentId,
      patientUid: patient.firebaseUid || `user_${patient.id}`,
      doctorUid: doctor.firebaseUid || `doctor_${doctor.id}`,
      patientId: patient.id,
      doctorId: doctor.id,
    });

    console.log(`Synchronisation Firebase réussie pour l'appointment ${appointmentId}`);
  } catch (err) {
    console.error(`Erreur Firebase :`, err.message);
  }
}
