'use strict';

const { createCoreController } = require('@strapi/strapi').factories;
const service = require('../services/creneau-horaire');

const formatTime = (time) => {
  if (time && typeof time === 'string' && time.length === 5 && time.includes(':')) {
    return `${time}:00.000`;
  }
  return time;
};

module.exports = createCoreController('api::creneau-horaire.creneau-horaire', ({ strapi }) => ({
  // ✅ find et findOne hérités automatiquement

  async create(ctx) {
    try {
      const { startTime, endTime, dayplan } = ctx.request.body.data;
      
      // On récupère le documentId du plan_journee car Strapi v5 préfère ça
      const dayPlan = await strapi.db.query('api::plan-journee.plan-journee').findOne({
        where: { id: parseInt(dayplan) }
      });

      if (!dayPlan) return ctx.badRequest('Jour introuvable');

      const result = await strapi.documents('api::creneau-horaire.creneau-horaire').create({
        data: {
          heure_debut: startTime + ':00',
          heure_fin: endTime + ':00',
          plan_journee: dayPlan.documentId,
          est_actif: true
        }
      });
      
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async update(ctx) {
    try {
      const { id } = ctx.params;
      const { startTime, endTime, isActive } = ctx.request.body.data;
      
      const updateData = {};
      if (startTime) updateData.heure_debut = startTime + ':00';
      if (endTime) updateData.heure_fin = endTime + ':00';
      if (isActive !== undefined) updateData.est_actif = isActive;

      const result = await strapi.documents('api::creneau-horaire.creneau-horaire').update({
        documentId: id,
        data: updateData
      });
      ctx.send({ data: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async delete(ctx) {
    try {
      const { id } = ctx.params;
      // On tente par ID numérique puis par documentId
      try {
        await strapi.db.query('api::creneau-horaire.creneau-horaire').delete({ where: { id } });
      } catch (e) {
        await strapi.documents('api::creneau-horaire.creneau-horaire').delete({ documentId: id });
      }
      ctx.send({ message: 'Supprimé' });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },
}));
