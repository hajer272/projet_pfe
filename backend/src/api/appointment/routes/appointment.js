module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/appointments',
      handler: 'appointment.create',
      config: {
        auth: false, // Public pour faciliter les tests du patient
        policies: ['global::authMiddleware', 'global::isPatient']
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id',
      handler: 'appointment.create',
      config: {
        auth: false, // Normalement sécurisé avec global::isReceptionist
        policies: ['global::authMiddleware']
      },
    },
    {
      method: 'PUT',
      path: '/appointment/:id/cancel',
      handler: 'appointment.cancel',
      config: {
        auth: false, // Public pour tester le clic patient
        policies: ['global::authMiddleware']
      },
    },
     {
      method: 'GET',
      path: '/appointment/my',
      handler: 'appointment.myAppointments',
      config: {
        auth: false, // Public pour tester le clic patient
        policies: ['global::authMiddleware']
      },
    }
  ],
};
