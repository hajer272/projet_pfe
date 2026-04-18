'use strict';

/**
 * Custom service for Service.
 */

module.exports = {
  async createService({ nom, description, image, gallerie_service }) {
    return await strapi.entityService.create('api::service.service', {
      data: {
        nom,
        description,
        image: image || null,
        gallerie_service: gallerie_service || [],
        publishedAt: new Date()
      },
      populate: ['image', 'gallerie_service']
    });
  }
};