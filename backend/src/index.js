'use strict';

module.exports = {
  /**
   * An asynchronous register function that runs before
   * your application is initialized.
   */
  register(/*{ strapi }*/) {},

  /**
   * An asynchronous bootstrap function that runs before
   * your application gets started.
   */
    async bootstrap({ strapi }) {
      if (!process.env.OPENROUTER_API_KEY) {
        strapi.log.warn('[ai-agent] OPENROUTER_API_KEY manquant dans .env');
      }

      // Log all users to see their emails and roles
      try {
        const users = await strapi.db.query("plugin::users-permissions.user").findMany();
        console.log("=== LISTE DES UTILISATEURS EN BASE ===");
        users.forEach(u => {
          console.log(`- Rôle: "${u.user_role}" | E-mail: "${u.email}" | Username: "${u.username}"`);
        });
        console.log("======================================");
      } catch (err) {
        console.error("Erreur lors du log des utilisateurs:", err);
      }

      const exist = await strapi.db.query("plugin::users-permissions.user").findOne({
        where: { email: "admin@gmail.com" }
      });

      if (!exist) {
        const role = await strapi.db.query("plugin::users-permissions.role").findOne({
          where: { type: "authenticated" }
        });

        await strapi.plugins['users-permissions'].services.user.add({
          username: "admin",
          email: "admin@gmail.com",
          password: "admin123",
          role: role.id,
          user_role: "admin"
        });
        console.log("Admin created");
      }

      // ── Migration one-time: corriger les usernames incorrects des réceptionnistes ──
      try {
        const badReceptionists = await strapi.db.query("plugin::users-permissions.user").findMany({
          where: { user_role: "receptionist", username: "admin2@clinic.com" }
        });
        if (badReceptionists.length > 0) {
          console.log(`[Migration] Correction de ${badReceptionists.length} username(s) de réceptionniste(s)...`);
          for (const u of badReceptionists) {
            // Dériver un username propre depuis l'email (ex: recep1@clinic.com → recep1)
            const cleanUsername = u.email.split('@')[0];
            await strapi.db.query("plugin::users-permissions.user").update({
              where: { id: u.id },
              data: { username: cleanUsername }
            });
            console.log(`[Migration] User #${u.id} (${u.email}): username mis à jour → ${cleanUsername}`);
          }
          console.log("[Migration] Correction des usernames réceptionnistes terminée.");
        }
      } catch (e) {
        console.error("[Migration] Erreur correction usernames réceptionnistes:", e.message);
      }

      // Lancement du vérificateur de rendez-vous (toutes les heures)
      setInterval(async () => {
        await sendAppointmentReminders(strapi);
      }, 1000 * 60 * 60);
      
      await sendAppointmentReminders(strapi);
   },
};

async function sendAppointmentReminders(strapi) {
  const { sendPushNotification } = require('./firebase/firebase.service');
  
  const tomorrow = new Date();
  tomorrow.setDate(tomorrow.getDate() + 1);
  const tomorrowStr = tomorrow.toISOString().split('T')[0];

  console.log(`[Cron] Vérification des RDV pour le ${tomorrowStr}...`);

  try {
    const appointments = await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
      filters: {
        date_rendez_vous: { $contains: tomorrowStr },
        statut_rendez_vous: 'CONFIRMED'
      },
      populate: ['patient', 'docteur', 'creneau_horaire']
    });

    for (const app of appointments) {
      if (app.patient?.token_fcm) {
        const time = app.creneau_horaire?.heure_debut ? app.creneau_horaire.heure_debut.substring(0, 5) : "";
        await sendPushNotification(
          app.patient.token_fcm,
          "Rappel de Rendez-vous 🗓️",
          `N'oubliez pas votre RDV demain à ${time} avec Dr. ${app.docteur?.nom || 'votre médecin'}.`,
          { appointmentId: String(app.id) }
        );
      }
    }
  } catch (err) {
    console.error("[Cron] Erreur lors de l'envoi des rappels:", err);
  }
}
