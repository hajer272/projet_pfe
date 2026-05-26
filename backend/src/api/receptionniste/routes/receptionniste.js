module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/receptionist/register',
      handler: 'receptionniste.registerreceptionist',
      config: { auth: false },
    },
    {
      method: 'PUT',
      path: '/receptionist/update/:id',
      handler: 'receptionniste.updatereceptionistProfile',
      config: { auth: false },
    },
    {
      method: 'DELETE',
      path: '/receptionist/delete/:id',
      handler: 'receptionniste.deletereceptionistProfile',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/receptionist/all',
      handler: 'receptionniste.getAllreceptionists',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/receptionist/me',
      handler: 'receptionniste.getMe',
      config: { auth: false, policies: ['global::authMiddleware'] },
    },
    {
      method: 'POST',
      path: '/receptionist/repair-categories',
      handler: 'receptionniste.repairCategories',
      config: { auth: false },
    },
    {
      method: 'POST',
      path: '/receptionist/restore',
      handler: 'receptionniste.restore',
      config: { auth: false },
    },
  ],
};
