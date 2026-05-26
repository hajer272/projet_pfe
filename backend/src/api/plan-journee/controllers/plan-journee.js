'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::plan-journee.plan-journee', ({ strapi }) => ({

  async getByDate(ctx) {
    try {
      const { date } = ctx.query;
      const result = await strapi.entityService.findMany('api::plan-journee.plan-journee', {
        filters: { date },
        populate: ['time_slots'],
      });
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async update(ctx) {
    try {
      const { id } = ctx.params;
      const { data } = ctx.request.body;

      console.log(`UPDATE Dayplan #${id}:`, JSON.stringify(data));

      const updated = await strapi.entityService.update('api::plan-journee.plan-journee', id, {
        data: {
          type_journee: data.type_journee || data.dayType,
          notes: data.notes,
        }
      });

      console.log('Dayplan updated:', updated);
      ctx.send({ data: updated });
    } catch (err) {
      console.error('ERROR updating dayplan:', err);
      ctx.badRequest(err.message);
    }
  },
}));
