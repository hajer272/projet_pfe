'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/dayplans',          handler: 'plan-journee.find',      config: { auth: false } },
    { method: 'GET',    path: '/dayplans/:id',       handler: 'plan-journee.findOne',   config: { auth: false } },
    { method: 'POST',   path: '/dayplans',           handler: 'plan-journee.create',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'PUT',    path: '/dayplans/:id',       handler: 'plan-journee.update',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'DELETE', path: '/dayplans/:id',       handler: 'plan-journee.delete',    config: { auth: false, policies: ['global::authMiddleware'] } },
    { method: 'GET',    path: '/dayplans/by-date',   handler: 'plan-journee.getByDate', config: { auth: false } },
  ],
};
