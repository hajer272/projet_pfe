'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::doctor.doctor', ({ strapi }) => ({

  async getAllDoctors(ctx) {
    try {
      // On récupère les docteurs via le service qui formate les données (nom, email, etc.)
      const result = await strapi.service('api::doctor.doctor').getDoctors();
      console.log("Nombre de docteurs trouvés:", result.length);
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getAllDoctors:", err);
      ctx.badRequest(err.message);
    }
  },

  async getMyProfile(ctx) {
    try {
      const userId = ctx.state.user.id;
      const doctors = await strapi.entityService.findMany('api::doctor.doctor', {
        filters: { user: { id: userId } },
        populate: {
          user: true,
          weekagendas: { populate: { dayplans: { populate: ['time_slots'] } } }
        },
      });
      if (!doctors || doctors.length === 0) return ctx.notFound('Profil introuvable');
      ctx.send({ data: doctors[0] });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async getDoctorAgenda(ctx) {
    try {
      const { id } = ctx.params;
      const doctors = await strapi.entityService.findMany('api::doctor.doctor', {
        filters: { user: { id: id } },
        populate: {
          weekagendas: { populate: { dayplans: { populate: { time_slots: { filters: { isActive: true }, sort: { startTime: 'asc' } } } } } }
        }
      });
      if (!doctors || doctors.length === 0) return ctx.notFound('Agenda introuvable');
      ctx.send({ data: doctors[0].weekagendas });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async initializeAgenda(ctx) {
    try {
      const userId = ctx.state.user.id;
      const doctors = await strapi.entityService.findMany('api::doctor.doctor', {
        filters: { user: { id: userId } },
        limit: 1,
      });
      if (!doctors || doctors.length === 0) return ctx.badRequest('Profil introuvable');
      
      const doctorId = doctors[0].id;
      const weekStartDate = new Date().toISOString().substring(0, 10);
      
      const weekAgenda = await strapi.entityService.create('api::weekagenda.weekagenda', {
        data: {
          weekStartDate,
          status: 'Published',
          doctor: doctorId,
          publishedAt: new Date().toISOString()
        }
      });

      const englishDays = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
      const baseDate = new Date(weekStartDate);

      for (let i = 0; i < englishDays.length; i++) {
        const currentDayDate = new Date(baseDate);
        currentDayDate.setDate(baseDate.getDate() + i);
        const formattedDate = currentDayDate.toISOString().substring(0, 10);

        await strapi.entityService.create('api::dayplan.dayplan', {
          data: {
            dayOfWeek: englishDays[i],
            date: formattedDate,
            dayType: 'normal',
            week_agenda: weekAgenda.id,
            publishedAt: new Date().toISOString()
          }
        });
      }
      ctx.send({ message: "Agenda initialisé", success: true });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async registerDoctor(ctx) {
    try {
      const result = await strapi.service('api::doctor.doctor').registerDoctor(ctx.request.body);
      ctx.send({ message: "Succès", user: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async updateDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::doctor.doctor').updateDoctor(id, ctx.request.body);
      ctx.send({ message: "Succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async deleteDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::doctor.doctor').deleteDoctor(id);
      ctx.send({ message: "Succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  }
}));