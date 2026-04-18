module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/doctor/register',
      handler: 'doctor.registerDoctor',
      config: {
        auth: false, // Permet un accès complètement public
      },
    },
    {
      method: 'PUT',
      path: '/doctor/update/:id',
      handler: 'doctor.updateDoctorProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'DELETE',
      path: '/doctor/delete/:id',
      handler: 'doctor.deleteDoctorProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
    {
      method: 'GET',
      path: '/doctor/all',
      handler: 'doctor.getAllDoctors',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor'],
      },
    },
  ],
};
