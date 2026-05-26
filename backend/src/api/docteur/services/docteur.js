'use strict';

const { createCoreService } = require('@strapi/strapi').factories;

let sendEmail;
try {
  sendEmail = require("../../../utils/email").sendEmail;
} catch (e) {}

module.exports = createCoreService('api::docteur.docteur', ({ strapi }) => ({
  async registerDoctor(data) {
    const { username, nom, email, password, adresse, telephone, specialite, categorie, photo_profil } = data;
    const finalUsername = username || nom;
    const finalAddress = adresse || data.address;
    const finalPhone = telephone || data.phone;
    const finalSpeciality = specialite || data.speciality;
    const finalCategory = categorie || data.categoryId;
    const finalPhoto = photo_profil || data.photo_profile;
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

    let user;
    try {
      user = await strapi
        .plugin("users-permissions")
        .service("user")
        .add({
          username: finalUsername,
          email: emailLower,
          password: finalPassword,
          role: role.id,
          user_role: "doctor",
          confirmed: true
        });
    } catch (err) {
      console.error("Failed to create user:", err);
      if (err.message.includes('username') || err.message.includes('unique')) {
        throw new Error("Ce nom d'utilisateur ou cet email est déjà utilisé par un autre compte.");
      }
      throw new Error("Erreur lors de la création du compte utilisateur: " + err.message);
    }

    console.log("doctor user created:", user.id);

    let profile;
    try {
      profile = await strapi.entityService.create(
        "api::docteur.docteur",
        {
          data: {
            nom: nom || username || "Docteur",
            specialite: finalSpeciality || "Généraliste",
            adresse: finalAddress || null,
            telephone: finalPhone || null,
            user: user.id,
            categorie: finalCategory || null,
            photo_profil: finalPhoto || null,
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
          `Bonjour Dr. ${finalUsername}\n\nVotre compte a été créé avec succès.\nEmail: ${email}\nMot de passe: ${finalPassword}\nSpécialité: ${finalSpeciality || 'Généraliste'}\n\nBienvenue dans notre équipe médicale !`
        );
      } catch (err) { console.error('Email doctor registration failed:', err.message); }
    }

    return user;
  },

  async updateDoctor(userId, data) {
    const { username, email, adresse, telephone, specialite, categorie, photo_profil, address, phone, speciality, categoryId, photo_profile } = data;
    const finalAddress = adresse || address;
    const finalPhone = telephone || phone;
    const finalSpeciality = specialite || speciality;
    const finalCategory = categorie || categoryId;
    const finalPhoto = photo_profil || photo_profile;
    const user = await strapi.db
      .query("plugin::users-permissions.user")
      .findOne({ where: { id: userId } });
    
    if (!user) throw new Error("Docteur introuvable");
    if (user.user_role !== "doctor" && user.user_role !== "Doctor") throw new Error("Vous ne pouvez modifier que les docteurs");
    
    if (email && email !== user.email) {
      const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
      if (existing) throw new Error("Email déjà existant");
    }
    
    const updateUser = await strapi.db.query("plugin::users-permissions.user").update({
      where: { id: userId },
      data: { username, email }
    });
    
    const doctorProfile = await strapi.db.query("api::docteur.docteur").findOne({ where: { user: userId } });
    
    if (doctorProfile) {
      await strapi.db.query("api::docteur.docteur").update({
        where: { id: doctorProfile.id },
        data: { nom: username, adresse: finalAddress, telephone: finalPhone, specialite: finalSpeciality, categorie: finalCategory, photo_profil: finalPhoto }
      });
    } else {
      await strapi.entityService.create("api::docteur.docteur", {
        data: {
          nom: username || "Docteur",
          specialite: finalSpeciality || "Généraliste",
          adresse: finalAddress || null,
          telephone: finalPhone || null,
          user: userId,
          categorie: finalCategory || null,
          photo_profil: finalPhoto || null,
          publishedAt: new Date()
        }
      });
    }
    
    return updateUser;
  },

  async deleteDoctor(targetId) {
    console.log("DEBUG: deleteDoctor called for ID:", targetId);
    
    // 1. Chercher d'abord via profil Docteur (par id numérique ou documentId)
    let doctorProfile = await strapi.db.query("api::docteur.docteur").findOne({
      where: {
        $or: [
          { id: isNaN(targetId) ? undefined : parseInt(targetId) },
          { documentId: String(targetId) }
        ]
      },
      populate: ['user']
    });

    let user = doctorProfile?.user || null;

    // 2. Si non trouvé via profil, chercher si c'est un ID utilisateur directement
    if (!user) {
      user = await strapi.db.query("plugin::users-permissions.user").findOne({
        where: {
          $or: [
            { id: isNaN(targetId) ? undefined : parseInt(targetId) },
            { documentId: String(targetId) }
          ]
        }
      });
      if (user) {
        doctorProfile = await strapi.db.query("api::docteur.docteur").findOne({
          where: { user: user.id },
          populate: ['user']
        });
      }
    }

    if (!user && !doctorProfile) {
      throw new Error(`Docteur introuvable pour l'ID: ${targetId}`);
    }
    
    const userRole = user?.user_role?.toLowerCase();
    if (user && userRole !== "doctor") {
      throw new Error(`Vous ne pouvez supprimer que les docteurs (Rôle actuel: ${userRole})`);
    }
      
    // 3. Suppression propre du profil via Documents API (supprime draft + published)
    if (doctorProfile?.documentId) {
      console.log("DEBUG: Deleting doctor profile documentId:", doctorProfile.documentId);
      try {
        await strapi.documents("api::docteur.docteur").delete({
          documentId: doctorProfile.documentId
        });
      } catch (e) {
        console.error("DEBUG: Error deleting doctor profile:", e.message);
      }
    }
    
    // 4. Suppression de l'utilisateur associé
    if (user) {
      console.log("DEBUG: Deleting user ID:", user.id);
      try {
        await strapi.db.query("plugin::users-permissions.user").delete({
          where: { id: user.id }
        });
      } catch (e) {
        console.error("DEBUG: Error deleting user:", e.message);
      }
    }

    return { message: "Docteur supprimé avec succès", userId: user?.id, deletedDocumentId: doctorProfile?.documentId };
  },

  async getDoctors(categoryId = null) {
    const numericCategoryId = categoryId ? parseInt(categoryId, 10) : null;

    // ✅ Strapi v5 fix: use strapi.db.query instead of entityService.findMany
    // entityService.findMany fails to filter by relation (categorie) in Strapi v5
    const whereClause = numericCategoryId && !isNaN(numericCategoryId)
      ? { categorie: { id: numericCategoryId } }
      : {};

    if (numericCategoryId) {
      console.log(`getDoctors - Filtering by categoryId: ${numericCategoryId}`);
    } else {
      console.log('getDoctors - No category filter, returning all doctors');
    }

    const doctors = await strapi.db.query('api::docteur.docteur').findMany({
      where: whereClause,
      populate: ['user', 'categorie', 'avis', 'photo_profil']
    });

    console.log(`getDoctors - Found ${doctors.length} doctor profiles in DB.`);

    const result = doctors.map(profile => {
      // Calcul de la moyenne des notes
      let avgRating = 0;
      if (profile.avis && profile.avis.length > 0) {
        const sum = profile.avis.reduce((acc, rev) => acc + (rev.note || 0), 0);
        avgRating = sum / profile.avis.length;
      }

      return {
        id: profile.id,
        nom: profile.nom || profile.user?.username || "Docteur",
        email: profile.user?.email || "N/A",
        adresse: profile.adresse || null,
        telephone: profile.telephone || null,
        specialite: profile.specialite || profile.categorie?.name || "Généraliste",
        categorie: profile.categorie || null,
        photo_profil: profile.photo_profil || null,
        profileId: profile.id,
        documentId: profile.documentId,
        userId: profile.user?.id || null,
        avgRating: parseFloat(avgRating.toFixed(1)),
        reviewsCount: profile.avis?.length || 0
      };
    });

    // Trier par note moyenne décroissante
    result.sort((a, b) => b.avgRating - a.avgRating);

    return result;
  }
}));
