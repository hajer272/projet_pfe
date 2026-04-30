'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/dayplans',          handler: 'dayplan.find',      config: { auth: false } },
    { method: 'GET',    path: '/dayplans/:id',       handler: 'dayplan.findOne',   config: { auth: false } },
    { method: 'POST',   path: '/dayplans',           handler: 'dayplan.create',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'PUT',    path: '/dayplans/:id',       handler: 'dayplan.update',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'DELETE', path: '/dayplans/:id',       handler: 'dayplan.delete',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'GET',    path: '/dayplans/by-date',   handler: 'dayplan.getByDate', config: { auth: false } },
  ],
};