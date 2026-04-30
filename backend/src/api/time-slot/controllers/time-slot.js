'use strict';

const { createCoreController } = require('@strapi/strapi').factories;
const service = require('../services/time-slot');

const formatTime = (time) => {
  if (time && typeof time === 'string' && time.length === 5 && time.includes(':')) {
    return `${time}:00.000`;
  }
  return time;
};

module.exports = createCoreController('api::time-slot.time-slot', ({ strapi }) => ({
  // ✅ find et findOne hérités automatiquement

  async create(ctx) {
    try {
      const data = ctx.request.body.data;
      if (data) {
        data.startTime = formatTime(data.startTime);
        data.endTime = formatTime(data.endTime);
      }

      if (!data.dayplan || isNaN(parseInt(data.dayplan))) {
        return ctx.badRequest('Le champ dayplan doit être l\'ID numérique d\'un DayPlan existant.');
      }

      const dayPlan = await strapi.db.query('api::dayplan.dayplan').findOne({
        where: { id: parseInt(data.dayplan) }
      });

      if (!dayPlan) return ctx.badRequest(`DayPlan ID ${data.dayplan} introuvable`);

      if (dayPlan.dayType === 'Off') {
        return ctx.badRequest(`Ce jour (${dayPlan.dayOfWeek}) est fermé. Impossible d'y créer un créneau.`);
      }

      const result = await service.createSlot({
        ...data,
        dayplan: parseInt(data.dayplan)
      });
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async update(ctx) {
    try {
      const { id } = ctx.params;
      const data = ctx.request.body.data;
      if (data) {
        data.startTime = formatTime(data.startTime);
        data.endTime = formatTime(data.endTime);
      }
      const result = await service.updateSlot(id, data);
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async delete(ctx) {
    try {
      const { id } = ctx.params;
      await service.deleteSlot(id);
      ctx.send({ message: 'Créneau supprimé.' });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
}));