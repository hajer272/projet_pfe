'use strict';
const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::administrator.administrator', ({ strapi }) => ({
  async registeradministrator(ctx) {
    try {
      const data = ctx.request.body;
      const user = await strapi.service('api::administrator.administrator').registeradministrator(data);
      ctx.send({ message: "administrator créé avec succès", user });
    } catch (err) {
      console.error("Erreur register administrator", err.message);
      ctx.badRequest(err.message);
    }
  },
   async login(ctx) {
    try {
      const data = await strapi.service('api::administrator.administrator').loginUser(ctx.request.body);
      ctx.send(data);
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
  
  async updateadministratorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const data = ctx.request.body; 
      const result = await strapi.service('api::administrator.administrator').updateadministrator(id, data);
      ctx.send({ message: "administrator mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updateadministrator", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async deleteadministratorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::administrator.administrator').deleteadministrator(id);
      ctx.send({ message: "administrator supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé administrator", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async getAlladministrators(ctx) {
    try {
      const result = await strapi.service('api::administrator.administrator').getadministrators();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getadministrators", err.message);
      ctx.badRequest(err.message);
    }
  }
}));