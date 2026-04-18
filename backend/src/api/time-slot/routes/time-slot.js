'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/time-slots',
      handler: 'time-slot.create',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    {
      method: 'PUT',
      path: '/time-slots/:id',
      handler: 'time-slot.update',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    {
      method: 'DELETE',
      path: '/time-slots/:id',
      handler: 'time-slot.delete',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    // Standard routes can be added here if needed manually, 
    // or by merging with a core router if preferred.
  ]
};
