module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/patient/inscription',
      handler: 'patient.registerPatient',
      config: {
        auth: false,
      },
    },
    {
      method: 'PUT',
      path: '/patient/modifier/:id',
      handler: 'patient.updatePatientProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isClinicStaff'],
      },
    },
    {
      method: 'DELETE',
      path: '/patient/supprimer/:id',
      handler: 'patient.deletePatientProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isClinicStaff'],
      },
    },
    {
      method: 'GET',
      path: '/patients/moi',
      handler: 'patient.me',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/patient/tous',
      handler: 'patient.getAllPatients',
      config: {
        auth: false,
      },
    },
  ],
};
