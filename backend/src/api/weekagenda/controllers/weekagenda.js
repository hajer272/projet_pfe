'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::weekagenda.weekagenda', ({ strapi }) => ({
  // ✅ find, findOne, create, update, delete hérités automatiquement

  async publish(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.entityService.update('api::weekagenda.weekagenda', id, {
        data: { status: 'Published' }
      });
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async availableSlots(ctx) {
    try {
      const results = await strapi.entityService.findMany('api::weekagenda.weekagenda', {
        filters: { status: 'Published' },
        populate: ['dayplans', 'dayplans.time_slots'],
      });
      ctx.send({ data: results });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async doctorAgenda(ctx) {
    try {
      const { DoctorId } = ctx.params;
      const results = await strapi.entityService.findMany('api::weekagenda.weekagenda', {
        filters: { doctor: { id: DoctorId } },
        populate: ['dayplans', 'dayplans.time_slots'],
      });
      ctx.send({ data: results });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
}));