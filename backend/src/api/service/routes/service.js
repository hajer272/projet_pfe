'use strict';
module.exports = {
    routes: [
        {
      method: 'POST',
      path: '/admin/service',
      handler: 'service.createServiceController',
      config: {
        auth: false,
       // policies: ['global::authMiddleware', 'global::isAdmin'],
      },
    },
    ]
}
