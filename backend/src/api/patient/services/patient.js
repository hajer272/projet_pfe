'use strict';

const { createCoreService } = require('@strapi/strapi').factories;

let sendEmail;
try {
  sendEmail = require("../../../utils/email").sendEmail;
} catch (e) {}

module.exports = createCoreService('api::patient.patient', ({ strapi }) => ({
  async registerPatient(data) {
    const { username, email, password, address, phone } = data;

    const existing = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email } });

    if (existing) {
      throw new Error("Email déjà existant");
    }

    const role = await strapi.db
      .query("plugin::users-permissions.role")
      .findOne({ where: { type: "authenticated" } });

    const user = await strapi
      .plugin("users-permissions")
      .service("user")
      .add({
        username,
        email,
        password,
        role: role.id,
        user_role: "patient",
      });

    console.log("user created:", user.id);

    let profile;
    try {
      profile = await strapi.entityService.create(
        "api::patient.patient",
        {
          data: {
            address: address || null,
            phone: phone || null,
            user: user.id,
            publishedAt: new Date(), 
          },
        }
      );
      console.log("Patient created :", profile);
    } catch (err) {
      console.error("failed to create profile:", err);
      // Rollback user creation to avoid orphans
      await strapi.entityService.delete("plugin::users-permissions.user", user.id);
      throw err;
    }

    try {
      if(sendEmail) {
        await sendEmail(
          email,
          "Bienvenue dans notre application",
          `Bonjour ${username}\n\nVotre compte patient a été créé\nEmail: ${email}\nMot de passe: ${password}\n\nAdresse: ${address}\n`
        );
      }
    } catch (err) {
      console.log("error email", err);
    }

    return user;
  },

  async updatePatient(userId, {username, email, address, phone}) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
    
    if (!user) {
      throw new Error("Patient introuvable");
    }
    
    if (user.user_role !== "patient" && user.user_role !== "Patient") {
      throw new Error("Vous ne pouvez modifier que les patients");
    }
    
    if (email && email !== user.email) {
      const existing = await strapi.db
        .query("plugin::users-permissions.user")
        .findOne({ where: { email } });

      if (existing) {
        throw new Error("Email déjà existant");
      }
    }
    
    const updateUser = await strapi.entityService.update("plugin::users-permissions.user", userId, {
      data: { username, email }
    });
    
    const patientProfile = await strapi.db.query("api::patient.patient").findOne({
      where: { user: userId }
    });
    
    if (patientProfile) {
      await strapi.entityService.update("api::patient.patient", patientProfile.id, {
        data: { address, phone }
      });
    }
    
    return updateUser;
  },

  async deletePatient(userId) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
      
    if (!user) {
      throw new Error("Patient introuvable");
    }
    
    if (user.user_role !== "patient" && user.user_role !== "Patient") {
      throw new Error("Vous ne pouvez supprimer que les patients");
    }
      
    const patientProfile = await strapi.db.query("api::patient.patient").findOne({
      where: { user: userId }
    });
    
    if (patientProfile) {
      await strapi.entityService.delete("api::patient.patient", patientProfile.id);
    }
    
    await strapi.entityService.delete("plugin::users-permissions.user", userId);
    return { message: "Patient supprimé avec succès" };
  },

  async getPatients() {
    const users = await strapi.db
      .query("plugin::users-permissions.user")
      .findMany({ where: { user_role: "patient" } });
      
    const result = await Promise.all(
      users.map(async (user) => {
        const profile = await strapi.db.query("api::patient.patient").findOne({
          where: { user: user.id }
        });
        return {
          id: user.id,
          username: user.username,
          email: user.email,
          address: profile?.address || null,
          phone: profile?.phone || null
        };
      })
    );
    return result;
  }
}));
