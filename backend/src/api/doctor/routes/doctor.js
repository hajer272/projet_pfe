'use strict';

module.exports = {
  routes: [
    {
      method: 'GET',
      path: '/doctors/me',
      handler: 'doctor.getMyProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'POST',
      path: '/doctors/initialize-agenda',
      handler: 'doctor.initializeAgenda',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      }, 
    },
    {
      method: 'GET',
      path: '/doctors/:id/agenda',
      handler: 'doctor.getDoctorAgenda',
      config: { auth: false }, 
    },
    { method: 'GET',    path: '/doctors',     handler: 'doctor.find',    config: { auth: false } },
    { method: 'GET',    path: '/doctors/:id', handler: 'doctor.findOne', config: { auth: false } },
    { method: 'POST',   path: '/doctors',     handler: 'doctor.create',  config: { auth: false } },
    { method: 'PUT',    path: '/doctors/:id', handler: 'doctor.update',  config: { auth: false } },
    { method: 'DELETE', path: '/doctors/:id', handler: 'doctor.delete',  config: { auth: false } },

    { method: 'POST',   path: '/doctor/register',    handler: 'doctor.registerDoctor',      config: { auth: false } },
    { method: 'PUT',    path: '/doctor/update/:id',  handler: 'doctor.updateDoctorProfile', config: { auth: false } },
    { method: 'DELETE', path: '/doctor/delete/:id',  handler: 'doctor.deleteDoctorProfile', config: { auth: false } },
    { method: 'GET',    path: '/doctor/all',         handler: 'doctor.getAllDoctors',        config: { auth: false } },
  ],
};