'use strict';
const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::administrateur.administrateur', ({ strapi }) => ({
  async registeradministrator(ctx) {
    try {
      console.log("RECU SUR LE SERVEUR (PROJET_PFE):", ctx.request.body);
      let data = ctx.request.body;
      if (data.data) data = data.data;
      console.log("DONNEES EXTRAITES (PROJET_PFE):", data);
      const user = await strapi.service('api::administrateur.administrateur').registeradministrator(data);
      ctx.send({ message: "administrator créé avec succès", user });
    } catch (err) {
      console.error("Erreur register administrator", err.message);
      ctx.badRequest(err.message);
    }
  },
  async login(ctx) {
    try {
      const data = await strapi.service('api::administrateur.administrateur').loginUser(ctx.request.body);
      ctx.send(data);
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async googleLogin(ctx) {
    try {
      const data = await strapi.service('api::administrateur.administrateur').googleLoginUser(ctx.request.body);
      ctx.send(data);
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async updateadministratorProfile(ctx) {
    try {
      const { id } = ctx.params;
      console.log("UPDATE RECU POUR ID:", id);
      let data = ctx.request.body;
      if (data.data) data = data.data;
      console.log("DATA DE MISE A JOUR:", data);
      const result = await strapi.service('api::administrateur.administrateur').updateadministrator(id, data);
      ctx.send({ message: "administrator mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updateadministrator", err.message);
      ctx.badRequest(err.message);
    }
  },

  async deleteadministratorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::administrateur.administrateur').deleteadministrator(id);
      ctx.send({ message: "administrator supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé administrator", err.message);
      ctx.badRequest(err.message);
    }
  },

  async getAlladministrators(ctx) {
    try {
      const result = await strapi.service('api::administrateur.administrateur').getadministrators();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getadministrators", err.message);
      ctx.badRequest(err.message);
    }
  },

  async getStats(ctx) {
    try {
      const result = await strapi.service('api::administrateur.administrateur').getStats();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getStats", err.message);
      ctx.badRequest(err.message);
    }
  }
}));
