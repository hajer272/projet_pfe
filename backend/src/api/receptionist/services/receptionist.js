'use strict';
const { createCoreService } = require('@strapi/strapi').factories;
let sendEmail;
try { sendEmail = require("../../../utils/email").sendEmail; } catch (e) {}

module.exports = createCoreService('api::receptionist.receptionist', ({ strapi }) => ({
  async registerreceptionist(data) {
    const { username, email, password, address, phone, department, status, rating, specialty, schedule, shift } = data;
    const finalPassword = password || "receptionist123";

    const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
    if (existing) throw new Error("Email déjà existant");

    const role = await strapi.db.query("plugin::users-permissions.role").findOne({ where: { type: "authenticated" } });
    if (!role) throw new Error("Rôle 'authenticated' introuvable");

    const roleName = "receptionist";

    const user = await strapi.plugin("users-permissions").service("user").add({
      username, 
      email, 
      password: finalPassword, 
      role: role.id, 
      user_role: roleName,
    });

    let profile;
    try {
      profile = await strapi.entityService.create("api::receptionist.receptionist", {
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
        await sendEmail(email, "Compte receptionist créé", `Bonjour ${username}
Votre compte a été créé.
Email: ${email}
Mot de passe: ${password}
`);
      }
    } catch (err) { console.log("error email", err); }

    return user;
  },

  async updatereceptionist(userId, data) {
    const { username, email, address, phone, department, status, rating, specialty, schedule, shift } = data;
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { id: userId } });
    if (!user) throw new Error("Utilisateur introuvable");
    
    if (email && email !== user.email) {
      const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
      if (existing) throw new Error("Email déjà existant");
    }
    
    const updateUser = await strapi.entityService.update("plugin::users-permissions.user", userId, { data: { username, email } });
    
    const profile = await strapi.db.query("api::receptionist.receptionist").findOne({ where: { user: userId } });
    if (profile) {
      await strapi.entityService.update("api::receptionist.receptionist", profile.id, {
        data: { address, phone, department, status, rating, specialty, schedule, shift }
      });
    }
    return updateUser;
  },

  async deletereceptionist(userId) {
    const profile = await strapi.db.query("api::receptionist.receptionist").findOne({ where: { user: userId } });
    if (profile) await strapi.entityService.delete("api::receptionist.receptionist", profile.id);
    await strapi.entityService.delete("plugin::users-permissions.user", userId);
    return { message: "Supprimé avec succès" };
  },

  async getreceptionists() {
    const users = await strapi.db.query("plugin::users-permissions.user").findMany({ where: { user_role: "receptionist" } });
      
    const result = await Promise.all(
      users.map(async (user) => {
        const profile = await strapi.db.query("api::receptionist.receptionist").findOne({ where: { user: user.id } });
        return {
          id: user.id,
          nom: user.username,
          email: user.email,
          ...(profile || {})
        };
      })
    );
    return result;
  }
}));