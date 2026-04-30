'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/time-slots',     handler: 'time-slot.find',    config: { auth: false } },
    { method: 'GET',    path: '/time-slots/:id', handler: 'time-slot.findOne', config: { auth: false } },
    { method: 'POST',   path: '/time-slots',     handler: 'time-slot.create',  config: { auth: false } },
    { method: 'PUT',    path: '/time-slots/:id', handler: 'time-slot.update',  config: { auth: false } },
    { method: 'DELETE', path: '/time-slots/:id', handler: 'time-slot.delete',  config: { auth: false } },
  ],
};