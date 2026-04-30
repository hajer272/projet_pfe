module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/receptionist/register',
      handler: 'receptionist.registerreceptionist',
      config: { auth: false },
    },
    {
      method: 'PUT',
      path: '/receptionist/update/:id',
      handler: 'receptionist.updatereceptionistProfile',
      config: { auth: false },
    },
    {
      method: 'DELETE',
      path: '/receptionist/delete/:id',
      handler: 'receptionist.deletereceptionistProfile',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/receptionist/all',
      handler: 'receptionist.getAllreceptionists',
      config: { auth: false },
    },
  ],
};