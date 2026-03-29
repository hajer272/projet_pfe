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
      path: '/auth/change-password',
      handler: 'auth.changePassword',
      config: {
        auth: {}//indique que cette route nécessite une authentification, seul les utilisateurs connectés peuvent y accéder
      }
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
      method: 'PUT',
      path: '/auth/profile',
      handler: 'auth.updateProfile',
      config: {
        auth: false,
        policies:['global::authMiddleware'] //applique le middleware d'authentification à cette route, vérifie le token JWT avant d'accéder à la route
      },
    },


  ],
};