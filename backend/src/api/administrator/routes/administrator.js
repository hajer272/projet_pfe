module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/administrator/register',
      handler: 'administrator.registeradministrator',
      config: { auth: false },
    },
    {
      method: 'POST',
      path: '/administrator/login',
      handler: 'administrator.login',
      config: { auth: false },
    },
    {
      method: 'PUT',
      path: '/administrator/update/:id',
      handler: 'administrator.updateadministratorProfile',
      config: { auth: false },
    },
    {
      method: 'DELETE',
      path: '/administrator/delete/:id',
      handler: 'administrator.deleteadministratorProfile',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/administrator/all',
      handler: 'administrator.getAlladministrators',
      config: { auth: false },
    },
  ],
};