'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::doctor.doctor', ({ strapi }) => ({
  async registerDoctor(ctx) {
    try {
      const { username, email, password, address, phone, speciality } = ctx.request.body;
      const user = await strapi.service('api::doctor.doctor').registerDoctor({ username, email, password, address, phone, speciality });
      ctx.send({ message: "Médecin créé avec succès", user });
    } catch (err) {
      console.error("Erreur register Doctor", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async updateDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const data = ctx.request.body;
      const result = await strapi.service('api::doctor.doctor').updateDoctor(id, data);
      ctx.send({ message: "Médecin mis à jour avec succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
  
  async deleteDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::doctor.doctor').deleteDoctor(id);
      ctx.send({ message: "Médecin supprimé avec succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
  
  async getAllDoctors(ctx) {
    try {
      const result = await strapi.service('api::doctor.doctor').getDoctors();
      ctx.send(result);
    } catch (err) {
      ctx.badRequest(err.message);
    }
  }
}));
