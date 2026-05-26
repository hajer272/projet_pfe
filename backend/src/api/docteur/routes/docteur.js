'use strict';

module.exports = {
  routes: [
    { method: 'GET',    path: '/docteurs/liste',        handler: 'docteur.getAllDoctors',        config: { auth: false } },
    {
      method: 'GET',
      path: '/docteurs/me',
      handler: 'docteur.getMyProfile',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'POST',
      path: '/docteurs/initialiser-agenda',
      handler: 'docteur.initializeAgenda',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      }, 
    },
    {
      method: 'GET',
      path: '/docteurs/:id/agenda',
      handler: 'docteur.getDoctorAgenda',
      config: { auth: false }, 
    },
    { method: 'GET',    path: '/docteurs',     handler: 'docteur.find',    config: { auth: false } },
    { method: 'GET',    path: '/docteurs/:id', handler: 'docteur.findOne', config: { auth: false } },
    { method: 'POST',   path: '/docteurs',     handler: 'docteur.create',  config: { auth: false } },
    { method: 'PUT',    path: '/docteurs/:id', handler: 'docteur.update',  config: { auth: false } },
    { method: 'DELETE', path: '/docteurs/:id', handler: 'docteur.delete',  config: { auth: false } },
    { method: 'POST',   path: '/docteurs/inscription',    handler: 'docteur.registerDoctor',      config: { auth: false } },
    { method: 'PUT',    path: '/docteurs/modifier/:id',  handler: 'docteur.updateDoctorProfile', config: { auth: false } },
    { method: 'DELETE', path: '/docteurs/supprimer/:id',  handler: 'docteur.deleteDoctorProfile', config: { auth: false } },
  ],
};
