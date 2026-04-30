'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::patient.patient', ({ strapi }) => ({
  async registerPatient(ctx) {
    try {
      const { username, email, password, address, phone } = ctx.request.body;
      const user = await strapi.service('api::patient.patient').registerPatient({ username, email, password, address, phone });
      ctx.send({ message: "Patient créé avec succès", user });
    } catch (err) {
      console.error("Erreur register Patient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async updatePatientProfile(ctx) {
    try {
      const { id } = ctx.params;
      const data = ctx.request.body; 
      const result = await strapi.service('api::patient.patient').updatePatient(id, data);
      ctx.send({ message: "Patient mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updatePatient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async deletePatientProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::patient.patient').deletePatient(id);
      ctx.send({ message: "Patient supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé Patient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async me(ctx) {
    try {
      const user = ctx.state.user;
      if (!user) {
        ctx.status = 401;
        return ctx.body = { message: "Non authentifié" };
      }

      const patient = await strapi.db.query('api::patient.patient').findOne({
        where: { user: user.id }
      });

      if (!patient) {
        ctx.status = 404;
        return ctx.body = { message: "Profil patient introuvable" };
      }

      return ctx.send({ data: [patient] }); // On renvoie une liste pour rester compatible avec le code frontend existant
    } catch (err) {
      console.error("Erreur patient.me", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async getAllPatients(ctx) {
    try {
      const result = await strapi.service('api::patient.patient').getPatients();
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getPatients", err.message);
      ctx.badRequest(err.message);
    }
  }
}));
