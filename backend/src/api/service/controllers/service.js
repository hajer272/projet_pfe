'use strict';

/**
 * Custom controller for creating a Service.
 */

module.exports = {
  async createServiceController(ctx) {
    try {
      const { nom, description, image, gallerie_service } = ctx.request.body;
      const serviceService = strapi.service('api::service.service');

      const service = await serviceService.createService({
        nom,
        description,
        image,
        gallerie_service
      });

      ctx.body = service;
    } catch (err) {
      ctx.throw(400, err.message);
    }
  }
};