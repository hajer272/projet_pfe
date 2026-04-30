module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/appointments',
      handler: 'appointment.create',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id',
      handler: 'appointment.update',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id/confirm',
      handler: 'appointment.confirm',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isReceptionist'],
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id/cancel',
      handler: 'appointment.cancel',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id/activate',
      handler: 'appointment.activate',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'GET',
      path: '/appointments',
      handler: 'appointment.find',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/appointments/:id',
      handler: 'appointment.findOne',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/appointment/my',
      handler: 'appointment.myAppointments',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/appointment/doctor/my',
      handler: 'appointment.doctorAppointments',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    }
  ],
};
