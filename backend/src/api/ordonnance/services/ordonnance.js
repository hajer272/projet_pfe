'use strict';

/**
 * ordonnance service
 */

const { createCoreService } = require('@strapi/strapi').factories;

module.exports = createCoreService('api::ordonnance.ordonnance');
