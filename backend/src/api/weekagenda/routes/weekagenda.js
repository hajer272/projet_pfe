'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/weekagenda',
      handler: 'weekagenda.create',//.esm lcontrolleur
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    {
      method: 'PUT',
      path: '/weekagenda/:id/publish',
      handler: 'weekagenda.publish',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    {
      method: 'GET',
      path: '/weekagenda/available-slots',
      handler: 'weekagenda.availableSlots',
      config: {
        auth: false,
        policies: ['global::authMiddleware']
      }
    },
    {
      method: 'GET',
      path: '/weekagenda/doctor/:DoctorId',
      handler: 'weekagenda.doctorAgenda',
      config: {
        auth: false,
        policies: ['global::authMiddleware']
      }
    },
  ]
};