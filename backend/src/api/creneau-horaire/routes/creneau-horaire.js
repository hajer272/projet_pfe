'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/time-slots',     handler: 'creneau-horaire.find',    config: { auth: false } },
    { method: 'GET',    path: '/time-slots/:id', handler: 'creneau-horaire.findOne', config: { auth: false } },
    { method: 'POST',   path: '/time-slots',     handler: 'creneau-horaire.create',  config: { auth: false } },
    { method: 'PUT',    path: '/time-slots/:id', handler: 'creneau-horaire.update',  config: { auth: false } },
    { method: 'DELETE', path: '/time-slots/:id', handler: 'creneau-horaire.delete',  config: { auth: false } },
  ],
};
