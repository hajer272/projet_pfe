'use strict';
const { createCoreService } = require('@strapi/strapi').factories;
let sendEmail;
try { sendEmail = require("../../../utils/email").sendEmail; } catch (e) {}

module.exports = createCoreService('api::administrateur.administrateur', ({ strapi }) => ({
  async registeradministrator(data) {
    const { username, email, password, address, phone, department, status, rating, specialty, schedule, shift } = data;

    const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
    if (existing) throw new Error("Email déjà existant");

    const role = await strapi.db.query("plugin::users-permissions.role").findOne({ where: { type: "authenticated" } });

    const roleName = "admin";

    const user = await strapi.plugin("users-permissions").service("user").add({
      username, email, password, role: role.id, user_role: roleName,
    });

    let profile;
    try {
      profile = await strapi.entityService.create("api::administrateur.administrateur", {
        data: {
          address: address || null,
          phone: phone || null,
          department: department || null,
          status: status || null,
          rating: rating || null,
          specialty: specialty || null,
          schedule: schedule || null,
          shift: shift || null,
          user: user.id,
          publishedAt: new Date(), 
        },
      });
    } catch (err) {
      await strapi.entityService.delete("plugin::users-permissions.user", user.id);
      throw err;
    }

    try {
      if(sendEmail) {
        await sendEmail(email, "Compte administrator créé", `Bonjour ${username}
Votre compte a été créé.
Email: ${email}
Mot de passe: ${password}
`);
      }
    } catch (err) { console.log("error email", err); }

    return user;
  },
  async loginUser({ email, password }) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email } });

    if (!user) {
      throw new Error("Utilisateur non trouvé");
    }

    const valid = await strapi
      .plugin("users-permissions")
      .service("user")
      .validatePassword(password, user.password);

    if (!valid) {
      throw new Error("Mot de passe incorrect");
    }

    // Use Strapi's built-in JWT service
    const token = strapi.plugin('users-permissions').service('jwt').issue({ id: user.id });

    return { token, user };
  },

  async googleLoginUser({ email }) {
    const emailLower = email.toLowerCase();
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email: emailLower } });

    if (!user) {
      throw new Error("Aucun compte associé à cet e-mail n'a été trouvé.");
    }

    // Vérifier si le rôle de l'utilisateur est autorisé
    const allowedRoles = ['admin', 'administrator', 'receptionist'];
    if (!allowedRoles.includes(user.user_role)) {
      throw new Error(`Le rôle "${user.user_role}" n'est pas autorisé à accéder à ce tableau de bord.`);
    }

    // Use Strapi's built-in JWT service
    const token = strapi.plugin('users-permissions').service('jwt').issue({ id: user.id });

    return { token, user };
  },


  async updateadministrator(userId, data) {
    const { username, email, address, phone, department, status, rating, specialty, schedule, shift } = data;
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { id: userId } });
    if (!user) throw new Error("Utilisateur introuvable");
    
    if (email && email !== user.email) {
      const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
      if (existing) throw new Error("Email déjà existant");
    }
    
    const updateUser = await strapi.entityService.update("plugin::users-permissions.user", userId, { data: { username, email } });
    
    const profile = await strapi.db.query("api::administrateur.administrateur").findOne({ where: { user: userId } });
    if (profile) {
      await strapi.entityService.update("api::administrateur.administrateur", profile.id, {
        data: { address, phone, department, status, rating, specialty, schedule, shift }
      });
    }
    return updateUser;
  },

  async deleteadministrator(userId) {
    const profile = await strapi.db.query("api::administrateur.administrateur").findOne({ where: { user: userId } });
    if (profile) await strapi.entityService.delete("api::administrateur.administrateur", profile.id);
    await strapi.entityService.delete("plugin::users-permissions.user", userId);
    return { message: "Supprimé avec succès" };
  },

  async getadministrators() {
    const users = await strapi.db.query("plugin::users-permissions.user").findMany({ 
      where: { 
        $or: [
          { user_role: "admin" },
          { user_role: "administrator" }
        ]
      } 
    });
      
    const result = await Promise.all(
      users.map(async (user) => {
        const profile = await strapi.db.query("api::administrateur.administrateur").findOne({ where: { user: user.id } });
        return {
          ...(profile || {}),
          id: user.id, 
          username: user.username, 
          email: user.email,
          profileId: profile ? profile.id : null
        };
      })
    );
    return result;
  },

  async getStats() {
    // 1. Total Patients
    const patientsCount = await strapi.db.query("api::patient.patient").count() || 0;

    // 2. Total Doctors
    const doctorsCount = await strapi.db.query("api::docteur.docteur").count() || 0;

    // 3. Total Appointments (and by status)
    const appointmentsCount = await strapi.db.query("api::rendez-vous.rendez-vous").count() || 0;
    
    // Breakdown by status
    const pendingApps = await strapi.db.query("api::rendez-vous.rendez-vous").count({ where: { statut_rendez_vous: 'PENDING' } }) || 0;
    const confirmedApps = await strapi.db.query("api::rendez-vous.rendez-vous").count({ where: { statut_rendez_vous: 'CONFIRMED' } }) || 0;
    const completedApps = await strapi.db.query("api::rendez-vous.rendez-vous").count({ where: { statut_rendez_vous: 'COMPLETED' } }) || 0;
    const cancelledApps = await strapi.db.query("api::rendez-vous.rendez-vous").count({ where: { statut_rendez_vous: 'CANCELLED' } }) || 0;

    // 4. Total revenue
    let totalRevenue = 0;
    try {
      const payments = await strapi.db.query("api::paiement.paiement").findMany({
        where: { statut: 'REUSSI' }
      }) || [];
      totalRevenue = payments.reduce((sum, p) => sum + parseFloat(p.amount || 0), 0);
    } catch (err) {
      console.warn("Could not calculate payment stats:", err.message);
    }

    // 5. Doctor specialties breakdown
    let specialtiesBreakdown = [];
    try {
      const categories = await strapi.db.query("api::categorie.categorie").findMany({
        populate: ['docteurs']
      }) || [];
      specialtiesBreakdown = categories.map(cat => ({
        name: cat.nom,
        count: cat.docteurs ? cat.docteurs.length : 0
      }));
    } catch (err) {
      console.warn("Could not calculate specialty breakdown:", err.message);
    }

    return {
      kpis: {
        patients: patientsCount,
        doctors: doctorsCount,
        appointments: appointmentsCount,
        totalRevenue: totalRevenue
      },
      appointmentsBreakdown: {
        pending: pendingApps,
        confirmed: confirmedApps,
        completed: completedApps,
        cancelled: cancelledApps
      },
      specialtiesBreakdown
    };
  }
}));
