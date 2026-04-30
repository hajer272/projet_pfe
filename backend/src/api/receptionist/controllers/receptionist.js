'use strict';
const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::receptionist.receptionist', ({ strapi }) => ({
  async registerreceptionist(ctx) {
    try {
      const data = ctx.request.body;
      const user = await strapi.service('api::receptionist.receptionist').registerreceptionist(data);
      ctx.send({ message: "receptionist créé avec succès", user });
    } catch (err) {
      console.error("Erreur register receptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async updatereceptionistProfile(ctx) {
    try {
      const { id } = ctx.params;
      const data = ctx.request.body; 
      const result = await strapi.service('api::receptionist.receptionist').updatereceptionist(id, data);
      ctx.send({ message: "receptionist mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updatereceptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async deletereceptionistProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::receptionist.receptionist').deletereceptionist(id);
      ctx.send({ message: "receptionist supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé receptionist", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async getAllreceptionists(ctx) {
    try {
      const result = await strapi.service('api::receptionist.receptionist').getreceptionists();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getreceptionists", err.message);
      ctx.badRequest(err.message);
    }
  }
}));