'use strict';
const { createCoreService } = require('@strapi/strapi').factories;
let sendEmail;
try { sendEmail = require("../../../utils/email").sendEmail; } catch (e) {}

module.exports = createCoreService('api::receptionniste.receptionniste', ({ strapi }) => ({
  async registerreceptionist(data) {
    const { username, email, password, adresse, telephone, departement, statut, note, specialite, horaire, quart_travail, categorie, address, phone, department, status, rating, specialty, schedule, shift, category } = data;
    const finalPassword = password || "receptionist123";

    const existing = await strapi.db.query("plugin::users-permissions.user").findOne({ where: { email } });
    if (existing) throw new Error("Email déjà existant");

    const role = await strapi.db.query("plugin::users-permissions.role").findOne({ where: { type: "authenticated" } });
    if (!role) throw new Error("Rôle 'authenticated' introuvable");

    const user = await strapi.plugin("users-permissions").service("user").add({
      username, 
      email, 
      password: finalPassword, 
      role: role.id, 
      user_role: "receptionist",
    });

    let profile;
    try {
      let finalCategory = categorie || category;
      
      if (finalCategory && typeof finalCategory === 'string' && isNaN(finalCategory)) {
        const catObj = await strapi.db.query("api::categorie.categorie").findOne({ where: { documentId: finalCategory } });
        if (catObj) finalCategory = catObj.id;
      }

      // On récupère le nom de la catégorie pour le champ 'departement' (fallback)
      let categoryName = "";
      if (finalCategory) {
        const catObj = await strapi.db.query("api::categorie.categorie").findOne({ where: { id: finalCategory } });
        categoryName = catObj?.nom || catObj?.name || "";
      }

      profile = await strapi.entityService.create("api::receptionniste.receptionniste", {
        data: {
          adresse: adresse || address || null, 
          telephone: telephone || phone || null, 
          departement: categoryName || departement || department || null, 
          statut: statut || status || null, 
          note: note || rating || null, 
          specialite: specialite || specialty || null, 
          horaire: horaire || schedule || null, 
          quart_travail: quart_travail || shift || null,
          user: user.id,
          categorie: finalCategory && finalCategory !== "" ? finalCategory : null,
          publishedAt: new Date()
        }
      });
    } catch (err) {
      await strapi.db.query("plugin::users-permissions.user").delete({ where: { id: user.id } });
      throw err;
    }

    return user;
  },
  async updatereceptionist(identifier, data) {
    const { username, email, adresse, telephone, departement, statut, note, specialite, horaire, quart_travail, categorie, address, phone, department, status, rating, specialty, schedule, shift, category } = data;
    console.log("UPDATE RECEPTIONIST - Identifier:", identifier, "Data:", JSON.stringify(data));

    // Recherche exhaustive du profil
    let profile = await strapi.db.query("api::receptionniste.receptionniste").findOne({ 
      where: { 
        $or: [
          { id: identifier }, 
          { documentId: identifier }, 
          { user: { id: identifier } },
          { user: { documentId: identifier } }
        ] 
      },
      populate: ['user']
    });
    
    if (!profile) {
      console.error("UPDATE RECEPTIONIST - Profile not found for identifier:", identifier);
      throw new Error(`Réceptionniste non trouvée avec l'identifiant: ${identifier}`);
    }

    const userId = profile.user?.id;
    console.log("UPDATE RECEPTIONIST - Found Profile ID:", profile.id, "User ID:", userId);

    // 1. Mise à jour de l'utilisateur
    await strapi.entityService.update("plugin::users-permissions.user", userId, { 
      data: { username, email } 
    });
    
    // 2. Mise à jour du profil avec EntityService (très stable avec IDs numériques)
    let finalCategory = categorie || category;
    
    // Si c'est encore un documentId, on le résout
    if (finalCategory && typeof finalCategory === 'string' && isNaN(finalCategory)) {
      const catObj = await strapi.db.query("api::categorie.categorie").findOne({ where: { documentId: finalCategory } });
      if (catObj) finalCategory = catObj.id;
    }

    // On récupère le nom de la catégorie pour le champ 'departement' (fallback)
    let categoryName = "";
    if (finalCategory) {
      const catObj = await strapi.db.query("api::categorie.categorie").findOne({ where: { id: finalCategory } });
      categoryName = catObj?.nom || catObj?.name || "";
    }

    const result = await strapi.entityService.update("api::receptionniste.receptionniste", profile.id, {
      data: { 
        adresse: adresse || address, 
        telephone: telephone || phone, 
        departement: categoryName || departement || department, 
        statut: statut || status, 
        note: note || rating, 
        specialite: specialite || specialty, 
        horaire: horaire || schedule, 
        quart_travail: quart_travail || shift, 
        categorie: finalCategory && finalCategory !== "" ? finalCategory : null
      },
      populate: ['categorie']
    });
    
    return result;
  },

  async deletereceptionist(identifier) {
    // On cherche le profil
    let profile = await strapi.db.query("api::receptionniste.receptionniste").findOne({ 
      where: { 
        $or: [
          { id: isNaN(identifier) ? undefined : parseInt(identifier) }, 
          { documentId: String(identifier) }, 
          { user: { id: isNaN(identifier) ? undefined : parseInt(identifier) } },
          { user: { documentId: String(identifier) } }
        ] 
      },
      populate: ['user']
    });
    
    if (!profile) {
      throw new Error(`Réceptionniste introuvable pour suppression: ${identifier}`);
    }

    const userId = profile.user?.id;
    const documentId = profile.documentId;

    // 1. Suppression du profil par documentId pour nettoyer drafts et published
    console.log("DEBUG: Deleting receptionniste profile documentId:", documentId);
    try {
      await strapi.documents("api::receptionniste.receptionniste").delete({
        documentId: documentId
      });
    } catch (e) {
      console.error("DEBUG: Error deleting receptionniste profile:", e.message);
    }
    
    // 2. Suppression de l'utilisateur associé
    if (userId) {
      console.log("DEBUG: Deleting user ID:", userId);
      try {
        await strapi.db.query("plugin::users-permissions.user").delete({
          where: { id: userId }
        });
      } catch (e) {
        console.error("DEBUG: Error deleting user:", e.message);
      }
    }
    
    return { 
      message: "Supprimé avec succès", 
      deletedDocumentId: documentId,
      deletedUserId: userId 
    };
  },

  async getreceptionists() {
    const publishedProfiles = await strapi.documents("api::receptionniste.receptionniste").findMany({
      populate: ['user', 'categorie'],
      status: 'published'
    });
    
    const draftProfiles = await strapi.documents("api::receptionniste.receptionniste").findMany({
      populate: ['user', 'categorie'],
      status: 'draft'
    });
    
    // Merge drafts over published records to get the latest modifications
    const profilesMap = new Map();
    for (const p of publishedProfiles) profilesMap.set(p.documentId, p);
    for (const p of draftProfiles) profilesMap.set(p.documentId, p); // draft overwrites published
    
    const profiles = Array.from(profilesMap.values());
      
    console.log("GET RECEPTIONISTS - Raw profiles count:", profiles.length);
    if (profiles.length > 0) {
      console.log("GET RECEPTIONISTS - First profile category:", JSON.stringify(profiles[0].categorie));
    }

    return profiles.map(profile => {
      // Extraction ultra-robuste du nom de la catégorie avec fallback sur 'departement'
      const cat = profile.categorie;
      const catName = cat?.nom || cat?.name || (cat?.attributes?.nom) || profile.departement || 'Aucune';
      
      return {
        ...profile,
        id: profile.user?.id,
        documentId: profile.documentId,
        userName: profile.user?.username,
        userEmail: profile.user?.email,
        categoryName: catName,
        categorie: cat
      };
    });
  }
}));
