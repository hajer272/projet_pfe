module.exports = {
  // L'expression cron '0 * * * *' hyya à la minute 0 de chaque heure mithel 14h00, 15h00
  '0 * * * *': async ({ strapi }) => {
    console.log("Exécution du cron job : Vérification des rappels de rendez-vous...");

    // On importe la fonction d'envoi d'email
    let sendEmail;
    try { sendEmail = require('../src/utils/email').sendEmail; } catch (e) { return; }

    //y7seb l'intervalle de temps pour demain dans 24h
    const now = new Date();
    
    // heure de début 
    const tomorrowStart = new Date(now.getTime() + 24 * 60 * 60 * 1000);
    tomorrowStart.setMinutes(0, 0, 0); 
    
    //Heure de fin s3aa ba3d l'heure de début
    const tomorrowEnd = new Date(tomorrowStart.getTime() + 60 * 60 * 1000);

    try {
      //y7seb les rendez-vous confirmés pour demain dans l'intervalle de temps spécifié
      const appointments = await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
        filters: {
          statut_rendez_vous: 'CONFIRMED',
          date_rendez_vous: {
            $gte: tomorrowStart.toISOString(),
            $lt: tomorrowEnd.toISOString()
          }
        },
        populate: {
          patient: { populate: { user: true } },
          docteur: true,
          docteur_assigne: true,
          docteur_demande: true
        }
      });

      if (appointments.length === 0) {
        console.log("Aucun rappel à envoyer pour cette heure.");
        return;
      }

      //yb3th les emails de rappel pour chaque rendez-vous trouvé
      for (const appointment of appointments) {
        const patientEmail = appointment.patient?.user?.email;
        if (patientEmail) {
          const doc = appointment.docteur || appointment.docteur_assigne || appointment.docteur_demande;
          const doctorName = doc?.nom || 'votre médecin';
          const dateStr = appointment.date_rendez_vous
            ? new Date(appointment.date_rendez_vous).toLocaleString('fr-FR', { dateStyle: 'full', timeStyle: 'short' })
            : 'demain';

          const subject = "Rappel de votre rendez-vous de demain";
          const text = `Bonjour,\n\nCeci est un rappel automatique pour votre rendez-vous prévu demain avec le Dr. ${doctorName}.\nDate : ${dateStr}\n\nCordialement,\nL'équipe médicale`;

          try {
            await sendEmail(patientEmail, subject, text);
            console.log(`Rappel envoyé à ${patientEmail} pour le rendez-vous ${appointment.id}`);
          } catch (emailErr) {
            console.error(`Erreur envoi email rappel à ${patientEmail}:`, emailErr.message);
          }
        }
      }
    } catch (err) {
      console.error("Erreur lors de l'exécution du Cron Job :", err.message);
    }
  },
};
