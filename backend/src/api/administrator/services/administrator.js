'use strict';
const { createCoreService } = require('@strapi/strapi').factories;
let sendEmail;
try { sendEmail = require("../../../utils/email").sendEmail; } catch (e) {}

module.exports = createCoreService('api::administrator.administrator', ({ strapi }) => ({
  async registeradministrator(data) {
    const { username, email, password, address, phone, department, status, rating, specialty, schedule, shift } = data;

    const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
    if (existing) throw new Error("Email déjà existant");

    const role = await strapi.db.query("plugin::users-permissions.role").findOne({ where: { type: "authenticated" } });

    const roleName = "administrator";

    const user = await strapi.plugin("users-permissions").service("user").add({
      username, email, password, role: role.id, user_role: roleName,
    });

    let profile;
    try {
      profile = await strapi.entityService.create("api::administrator.administrator", {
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


  async updateadministrator(userId, data) {
    const { username, email, address, phone, department, status, rating, specialty, schedule, shift } = data;
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { id: userId } });
    if (!user) throw new Error("Utilisateur introuvable");
    
    if (email && email !== user.email) {
      const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
      if (existing) throw new Error("Email déjà existant");
    }
    
    const updateUser = await strapi.entityService.update("plugin::users-permissions.user", userId, { data: { username, email } });
    
    const profile = await strapi.db.query("api::administrator.administrator").findOne({ where: { user: userId } });
    if (profile) {
      await strapi.entityService.update("api::administrator.administrator", profile.id, {
        data: { address, phone, department, status, rating, specialty, schedule, shift }
      });
    }
    return updateUser;
  },

  async deleteadministrator(userId) {
    const profile = await strapi.db.query("api::administrator.administrator").findOne({ where: { user: userId } });
    if (profile) await strapi.entityService.delete("api::administrator.administrator", profile.id);
    await strapi.entityService.delete("plugin::users-permissions.user", userId);
    return { message: "Supprimé avec succès" };
  },

  async getadministrators() {
    const users = await strapi.db.query("plugin::users-permissions.user").findMany({ where: { user_role: "administrator" } });
      
    const result = await Promise.all(
      users.map(async (user) => {
        const profile = await strapi.db.query("api::administrator.administrator").findOne({ where: { user: user.id } });
        return {
          id: user.id, username: user.username, email: user.email,
          ...(profile || {})
        };
      })
    );
    return result;
  }
}));