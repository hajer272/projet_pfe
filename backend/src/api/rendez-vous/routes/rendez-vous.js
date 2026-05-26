module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/rendez-vous',
      handler: 'rendez-vous.create',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/:id',
      handler: 'rendez-vous.update',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/:id/confirmer',
      handler: 'rendez-vous.confirm',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isReceptionist'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/:id/annuler',
      handler: 'rendez-vous.cancel',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/:id/activer',
      handler: 'rendez-vous.activate',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/:id/terminer',
      handler: 'rendez-vous.complete',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'GET',
      path: '/rendez-vous/mes',
      handler: 'rendez-vous.myAppointments',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/rendez-vous/docteur/mes',
      handler: 'rendez-vous.doctorAppointments',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/rendez-vous',
      handler: 'rendez-vous.find',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/rendez-vous/:id',
      handler: 'rendez-vous.findOne',
      config: { 
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/rendez-vous/dossier-patient/:id',
      handler: 'rendez-vous.getPatientRecord',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'PUT',
      path: '/rendez-vous/dossier-patient/:id',
      handler: 'rendez-vous.updatePatientRecord',
      config: { 
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'DELETE',
      path: '/rendez-vous/supprimer/:id',
      handler: 'rendez-vous.deleteAppointment',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isClinicStaff'],
      },
    }
  ],
};
