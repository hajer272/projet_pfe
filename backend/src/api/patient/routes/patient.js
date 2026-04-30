module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/patient/register',
      handler: 'patient.registerPatient',
      config: {
        auth: false, // Permet un accès complètement public
      },
    },
    {
      method: 'PUT',
      path: '/patient/update/:id',
      handler: 'patient.updatePatientProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isPatient'],
      },
    },
    {
      method: 'DELETE',
      path: '/patient/delete/:id',
      handler: 'patient.deletePatientProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isPatient'],
      },
    },
    {
      method: 'GET',
      path: '/patients/me',
      handler: 'patient.me',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'GET',
      path: '/patient/all',
      handler: 'patient.getAllPatients',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isPatient'],
      },
    },
  ],
};
