'use strict';

const { createCoreService } = require('@strapi/strapi').factories;

let sendEmail;
try {
  sendEmail = require("../../../utils/email").sendEmail;
} catch (e) {}

module.exports = createCoreService('api::patient.patient', ({ strapi }) => ({
  async registerPatient(data) {
    const { username, email, password, adresse, telephone } = data;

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
            nom: username,
            adresse: adresse || null,
            telephone: telephone || null,
            user: user.id,
            publishedAt: new Date(), 
          },
        }
      );
      console.log("Patient profile created:", profile);
    } catch (err) {
      console.error("Failed to create patient profile:", err.message);
      // Rollback user creation to avoid orphans
      await strapi.entityService.delete("plugin::users-permissions.user", user.id);
      throw err;
    }

    try {
      if(sendEmail) {
        await sendEmail(
          email,
          "Bienvenue dans notre application",
          `Bonjour ${username}\n\nVotre compte patient a été créé\nEmail: ${email}\nMot de passe: ${password}\n\nAdresse: ${adresse}\n`
        );
      }
    } catch (err) {
      console.log("error email", err);
    }

    return user;
  },

  async updatePatient(userId, {username, email, adresse, telephone}) {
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
    
    const updateUser = await strapi.db.query("plugin::users-permissions.user").update({
      where: { id: userId },
      data: { username, email }
    });
    
    const patientProfile = await strapi.db.query("api::patient.patient").findOne({
      where: { user: { id: userId } }
    });
    
    if (patientProfile) {
      await strapi.db.query("api::patient.patient").update({
        where: { id: patientProfile.id },
        data: { nom: username, adresse: adresse, telephone: telephone }
      });
    } else {
      await strapi.entityService.create("api::patient.patient", {
        data: {
          nom: username,
          adresse: adresse || null,
          telephone: telephone || null,
          user: userId,
          publishedAt: new Date()
        }
      });
    }
    
    return updateUser;
  },

  async deletePatient(targetId) {
    console.log("DEBUG: deletePatient called for ID:", targetId);
    
    // 1. Chercher d'abord si c'est un utilisateur directement
    let user = await strapi.db.query("plugin::users-permissions.user").findOne({
      where: {
        $or: [
          { id: isNaN(targetId) ? undefined : parseInt(targetId) },
          { documentId: targetId }
        ]
      }
    });

    // 2. Si non trouvé, chercher si c'est un ID de profil Patient
    let patientProfile = null;
    if (!user) {
      patientProfile = await strapi.db.query("api::patient.patient").findOne({
        where: {
          $or: [
            { id: isNaN(targetId) ? undefined : parseInt(targetId) },
            { documentId: targetId }
          ]
        },
        populate: ['user']
      });
      
      if (patientProfile && patientProfile.user) {
        user = patientProfile.user;
        console.log("DEBUG: Found user via patient profile:", user.id);
      }
    } else {
      // Si on a trouvé l'utilisateur, on cherche son profil
      patientProfile = await strapi.db.query("api::patient.patient").findOne({
        where: { user: { id: user.id } }
      });
    }

    if (!user && !patientProfile) {
      throw new Error("Patient introuvable (utilisateur et profil non trouvés)");
    }
    
    if (user) {
      const userRole = user.user_role?.toLowerCase();
      if (userRole !== "patient") {
        throw new Error(`Vous ne pouvez supprimer que les patients (Rôle actuel: ${userRole})`);
      }
    }
      
    // 3. Suppression du profil patient
    if (patientProfile) {
      console.log("DEBUG: Deleting patient profile ID:", patientProfile.id);
      await strapi.db.query("api::patient.patient").delete({
        where: { id: patientProfile.id }
      });
    }
    
    // 4. Suppression de l'utilisateur
    if (user) {
      console.log("DEBUG: Deleting user ID:", user.id);
      await strapi.db.query("plugin::users-permissions.user").delete({
        where: { id: user.id }
      });
    }

    return { message: "Patient supprimé avec succès", userId: user ? user.id : null };
  },

  async getPatients() {
    try {
      const users = await strapi.db.query("plugin::users-permissions.user").findMany({
        where: {
          $or: [
            { user_role: "patient" },
            { user_role: "Patient" }
          ]
        }
      });
      
      if (!users) return [];

      const result = [];
      for (const user of users) {
        const profile = await strapi.db.query("api::patient.patient").findOne({
          where: { user: { id: user.id } }
        });
        
        result.push({
          id: user.id,
          profileId: profile?.id, // Useful for cleanup or direct ops
          documentId: user.documentId,
          username: user.username,
          nom: profile?.nom || user.username,
          email: user.email,
          adresse: profile?.adresse || null,
          telephone: profile?.telephone || null
        });
      }
      return result;
    } catch (err) {
      console.error("Error in getPatients service:", err);
      return [];
    }
  }
}));
