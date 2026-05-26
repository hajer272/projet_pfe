'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/weekagendas',     handler: 'agenda-semaine.find',    config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/:id', handler: 'agenda-semaine.findOne', config: { auth: false } },
    { method: 'POST',   path: '/weekagendas',     handler: 'agenda-semaine.create',  config: { auth: false } },
    { method: 'PUT',    path: '/weekagendas/:id', handler: 'agenda-semaine.update',  config: { auth: false } },
    { method: 'DELETE', path: '/weekagendas/:id', handler: 'agenda-semaine.delete',  config: { auth: false } },
    { method: 'PUT',    path: '/weekagendas/:id/publish',      handler: 'agenda-semaine.publish',        config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/available-slots',  handler: 'agenda-semaine.availableSlots', config: { auth: false } },
    { method: 'GET',    path: '/weekagendas/doctor/:DoctorId', handler: 'agenda-semaine.doctorAgenda',   config: { auth: false } },
  ],
};
