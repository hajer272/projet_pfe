'use strict';
const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::receptionniste.receptionniste', ({ strapi }) => ({
  async registerreceptionist(ctx) {
    try {
      const bodyData = ctx.request.body.data || ctx.request.body;
      const user = await strapi.service('api::receptionniste.receptionniste').registerreceptionist(bodyData);
      ctx.send({ message: "receptionist créé avec succès", user });
    } catch (err) {
      console.error("Erreur register receptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async updatereceptionistProfile(ctx) {
    try {
      const { id } = ctx.params;
      const bodyData = ctx.request.body.data || ctx.request.body; 
      const result = await strapi.service('api::receptionniste.receptionniste').updatereceptionist(id, bodyData);
      ctx.send({ message: "receptionist mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updatereceptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async deletereceptionistProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::receptionniste.receptionniste').deletereceptionist(id);
      ctx.send({ message: "receptionist supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé receptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async getAllreceptionists(ctx) {
    try {
      const result = await strapi.service('api::receptionniste.receptionniste').getreceptionists();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getreceptionists", err.message);
      ctx.badRequest(err.message);
    }
  },

  async getMe(ctx) {
    try {
      const user = ctx.state.user;
      if (!user) return ctx.unauthorized();

      // ✅ Strapi v5 fix: use strapi.db.query instead of entityService.findMany
      // entityService.findMany fails to filter by relation in Strapi v5
      const profile = await strapi.db.query('api::receptionniste.receptionniste').findOne({
        where: { user: { id: user.id } },
        populate: ['categorie', 'user']
      });

      if (!profile) return ctx.notFound("Profil réceptionniste non trouvé");

      let resolvedCategorie = profile.categorie;
      if (!resolvedCategorie && profile.departement) {
        const catByName = await strapi.db.query('api::categorie.categorie').findOne({
          where: { nom: { $containsi: profile.departement } }
        });
        if (catByName) {
          resolvedCategorie = catByName;
          // ✅ Strapi v5 fix: use strapi.db.query.update instead of entityService.update
          await strapi.db.query('api::receptionniste.receptionniste').update({
            where: { id: profile.id },
            data: { categorie: catByName.id }
          });
        }
      }

      const formattedProfile = {
        ...profile,
        category: resolvedCategorie,
        categorie: resolvedCategorie,
        departement: profile.departement
      };
      
      ctx.send({ data: formattedProfile });
    } catch (err) {
      console.error("Erreur getMe receptionist", err.message);
      ctx.badRequest(err.message);
    }
  },

  async restore(ctx) {
    try {
      const users = await strapi.db.query('plugin::users-permissions.user').findMany({
        where: { user_role: 'receptionist' }
      });
      
      const allCategories = await strapi.documents('api::categorie.categorie').findMany({
        status: 'published'
      });
      
      const blankProfiles = await strapi.documents('api::receptionniste.receptionniste').findMany({
        status: 'published'
      });
      for (const p of blankProfiles) {
        await strapi.documents('api::receptionniste.receptionniste').delete({ documentId: p.documentId });
      }

      let restored = 0;
      for (const user of users) {
        let catId = null;
        let dept = null;
        let quart = 'matin';
        
        if (user.email === 'recep@clinic.com') { dept = 'Rhumatologie'; }
        if (user.email === 'recep1@clinic.com') { dept = 'Gynécologie'; }
        if (user.email === 'recep2@clinic.com') { dept = 'Psychiatrie'; }
        if (user.email === 'recep3@clinic.com') { dept = 'Nutrition Diététique'; }
        if (user.email === 'recep4@clinic.com') { dept = 'Dermatologie'; quart = 'apres-midi'; }
        if (user.email === 'recep5@clinic.com') { dept = 'Pédiatrie'; }
        if (user.email === 'recep6@clinic.com') { dept = 'Cardiologie'; }
        if (user.email === 'recep7@clinic.com') { dept = 'Neurologie'; quart = 'apres-midi'; }
        if (user.email === 'recep8@clinic.com') { dept = 'Ophtalmologie'; }
        if (user.email === 'recep9@clinic.com') { dept = 'Médecine Générale'; quart = 'plein'; }
        if (user.email === 'recep10@clinic.com') { dept = 'ORL'; }
        if (user.email === 'recep11@clinic.com') { dept = 'Pneumologie'; }

        if (dept) {
          const matchedCat = allCategories.find(c =>
            (c.nom || '').toLowerCase().includes(dept.toLowerCase()) ||
            dept.toLowerCase().includes((c.nom || '').toLowerCase())
          );
          if (matchedCat) catId = matchedCat.documentId;
        }

        await strapi.documents('api::receptionniste.receptionniste').create({
          data: {
            telephone: '+21622061280',
            quart_travail: quart,
            departement: dept || 'Médecine Générale',
            categorie: catId,
            user: user.documentId
          },
          status: 'published'
        });
        restored++;
      }

      ctx.send({ message: `Restored ${restored} receptionists from user accounts.` });
    } catch (err) {
      console.error(err);
      ctx.badRequest(err.message);
    }
  },

  async repairCategories(ctx) {
    try {
      await require('../../../../fix_all.js')({ strapi });
      ctx.send({ message: "Repaired all relations." });
    } catch (err) {
      console.error(err);
      ctx.badRequest(err.message);
    }
  }
}));
