'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::dossier-medical.dossier-medical', ({ strapi }) => ({
  async getByPatient(ctx) {
    const { id } = ctx.params; // Patient ID
    const user = ctx.state.user;

    if (!user || (user.user_role !== 'doctor' && user.user_role !== 'admin')) {
      return ctx.forbidden('Seuls les médecins peuvent accéder aux dossiers des patients.');
    }

    try {
      const record = await strapi.db.query('api::dossier-medical.dossier-medical').findOne({
        where: { patient: { id: id } },
        populate: ['patient']
      });

      if (!record) {
        return ctx.notFound('Dossier médical non trouvé pour ce patient.');
      }

      return { data: record };
    } catch (err) {
      return ctx.badRequest(err.message);
    }
  },
}));
