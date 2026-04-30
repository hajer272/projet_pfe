'use strict';

const { createCoreService } = require('@strapi/strapi').factories;

let sendEmail;
try {
  sendEmail = require("../../../utils/email").sendEmail;
} catch (e) {}

module.exports = createCoreService('api::doctor.doctor', ({ strapi }) => ({
  async registerDoctor(data) {
    const { username, email, password, address, phone, speciality, categoryId, photo_profile } = data;
    const finalPassword = password || "doctor123";
    const emailLower = email.toLowerCase();

    const existing = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { email: emailLower } });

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
        email: emailLower,
        password: finalPassword,
        role: role.id,
        user_role: "doctor",
        confirmed: true
      });

    console.log("doctor user created:", user.id);

    let profile;
    try {
      profile = await strapi.entityService.create(
        "api::doctor.doctor",
        {
          data: {
            speciality: speciality || "Généraliste",
            address: address || null,
            phone: phone || null,
            user: user.id,
            category: categoryId || null,
            photo_profile: photo_profile || null,
            publishedAt: new Date(), 
          },
        }
      );
    } catch (err) {
      console.error("failed to create doctor profile:", err);
      await strapi.entityService.delete("plugin::users-permissions.user", user.id);
      throw err;
    }

    if (sendEmail) {
      try {
        await sendEmail(
          email,
          "Bienvenue Docteur",
          `Bonjour Dr. ${username}\n\nVotre compte a été créé\nEmail: ${email}\nMot de passe: ${finalPassword}\n\nSpécialité: ${speciality}`
        );
      } catch (err) {}
    }

    return user;
  },

  async updateDoctor(userId, {username, email, address, phone, speciality, categoryId, photo_profile}) {
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
    
    if (!user) throw new Error("Docteur introuvable");
    if (user.user_role !== "doctor" && user.user_role !== "Doctor") throw new Error("Vous ne pouvez modifier que les docteurs");
    
    if (email && email !== user.email) {
      const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
      if (existing) throw new Error("Email déjà existant");
    }
    
    const updateUser = await strapi.entityService.update("plugin::users-permissions.user", userId, {
      data: { username, email }
    });
    
    const doctorProfile = await strapi.db.query("api::doctor.doctor").findOne({ where: { user: userId } });
    
    if (doctorProfile) {
      await strapi.entityService.update("api::doctor.doctor", doctorProfile.id, {
        data: { address, phone, speciality, category: categoryId, photo_profile }
      });
    }
    
    return updateUser;
  },

  async deleteDoctor(userId) {
    const user = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { id: userId } });
    if (!user) throw new Error("Docteur introuvable");
    if (user.user_role !== "doctor" && user.user_role !== "Doctor") throw new Error("Vous ne pouvez supprimer que les docteurs");
      
    const doctorProfile = await strapi.db.query("api::doctor.doctor").findOne({ where: { user: userId } });
    if (doctorProfile) {
      await strapi.entityService.delete("api::doctor.doctor", doctorProfile.id);
    }
    
    await strapi.entityService.delete("plugin::users-permissions.user", userId);
    return { message: "Docteur supprimé avec succès" };
  },

  async getDoctors() {
    const users = await strapi.db.query("plugin::users-permissions.user").findMany({ 
      where: { 
        $or: [
          { user_role: "doctor" },
          { user_role: "Doctor" }
        ]
      } 
    });
    const result = await Promise.all(users.map(async (user) => {
      const profile = await strapi.db.query("api::doctor.doctor").findOne({ 
        where: { user: user.id },
        populate: ['category']
      });
      return {
        id: user.id,
        nom: user.username,
        email: user.email,
        address: profile?.address || null,
        phone: profile?.phone || null,
        speciality: profile?.speciality || null,
        category: profile?.category || null,
        photo_profile: profile?.photo_profile || null,
        profileId: profile?.id || profile?.documentId || null
      };
    }));
    return result;
  }
}));
