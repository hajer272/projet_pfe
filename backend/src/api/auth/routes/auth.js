module.exports = {
  routes: [
    {
      method: 'POST',//méthode HTTP utilisée pour la route, ici POST pour l'inscription
      path: '/auth/register',
      handler: 'auth.register', // doit correspondre au fichier auth.js
      config: {
        auth: false,//indique que cette route ne nécessite pas d'authentification, accessible à tous les utilisateurs
      },
    },
     {
      method: 'POST',
      path: '/auth/login',
      handler: 'auth.login', 
      config: {
        auth: false,
      },
    },
      {
      method: 'POST',
      path: '/auth/reset-password',
      handler: 'auth.resetPassword',
      config: {
        auth: false,
      },
    },
    
    {
      method: 'POST',
      path: '/auth/forgot-password',
      handler: 'auth.forgotPassword',
      config: {
        auth: false,
      },
    },
      {
  method: 'POST',
  path: '/auth/change-password',
  handler: 'auth.changePassword',
  config: {
    auth: { scope: [] } // JWT requis
  }
},
{
  method: 'GET',
  path: '/auth/me',
  handler: 'auth.getMe',
  config: {
    auth: false,
    policies: ['global::authMiddleware']
  }
},
{
  method: 'PUT',
  path: '/auth/profile',
  handler: 'auth.updateProfile',
  config: {
    auth: { scope: [] }, // JWT requis
    policies:['global::authMiddleware']
  }
},
{
  method: 'DELETE',
  path: '/auth/delete-account',
  handler: 'auth.deleteAccount',
  config: {
    auth: { scope: [] }, // JWT requis
    policies:['global::authMiddleware']
  }
}


  ],
};
