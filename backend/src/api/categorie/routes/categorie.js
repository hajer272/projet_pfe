'use strict';

const { createCoreRouter } = require('@strapi/strapi').factories;

module.exports = createCoreRouter('api::categorie.categorie', {
  config: {
    find: {
      auth: false,
      policies: ['global::authMiddleware']
    },
    findOne: {
      auth: false,
      policies: ['global::authMiddleware']
    },
    create: {
      auth: false,
      policies: ['global::authMiddleware', 'global::isClinicStaff']
    },
    update: {
      auth: false,
      policies: ['global::authMiddleware', 'global::isClinicStaff']
    },
    delete: {
      auth: false,
      policies: ['global::authMiddleware', 'global::isClinicStaff']
    }
  }
});
