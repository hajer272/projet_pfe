'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/weekagendas',     handler: 'weekagenda.find',    config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/:id', handler: 'weekagenda.findOne', config: { auth: false } },
    { method: 'POST',   path: '/weekagendas',     handler: 'weekagenda.create',  config: { auth: false } },
    { method: 'PUT',    path: '/weekagendas/:id', handler: 'weekagenda.update',  config: { auth: false } },
    { method: 'DELETE', path: '/weekagendas/:id', handler: 'weekagenda.delete',  config: { auth: false } },
    { method: 'PUT',    path: '/weekagendas/:id/publish',      handler: 'weekagenda.publish',        config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/available-slots',  handler: 'weekagenda.availableSlots', config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/doctor/:DoctorId', handler: 'weekagenda.doctorAgenda',   config: { auth: false } },
  ],
};