module.exports = {
  routes: [
    // ─── Routes anglaises (utilisées par l'application mobile Flutter) ───
    {
      method: 'POST',
      path: '/administrator/register',
      handler: 'administrateur.registeradministrator',
      config: { auth: false },
    },
    {
      method: 'POST',
      path: '/administrator/login',
      handler: 'administrateur.login',
      config: { auth: false },
    },
    {
      method: 'POST',
      path: '/administrator/google-login',
      handler: 'administrateur.googleLogin',
      config: { auth: false },
    },
    {
      method: 'PUT',
      path: '/administrator/update/:id',
      handler: 'administrateur.updateadministratorProfile',
      config: { auth: false },
    },
    {
      method: 'DELETE',
      path: '/administrator/delete/:id',
      handler: 'administrateur.deleteadministratorProfile',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/administrator/all',
      handler: 'administrateur.getAlladministrators',
      config: { auth: false },
    },

    // ─── Alias français (utilisés par le dashboard React admin) ───
    {
      method: 'GET',
      path: '/administrateur/tous',
      handler: 'administrateur.getAlladministrators',
      config: { auth: false },
    },
    {
      method: 'GET',
      path: '/administrateur/statistiques',
      handler: 'administrateur.getStats',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isAdmin']
      },
    },
    {
      method: 'GET',
      path: '/administrator/stats',
      handler: 'administrateur.getStats',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isAdmin']
      },
    },
    {
      method: 'POST',
      path: '/administrateur/inscription',
      handler: 'administrateur.registeradministrator',
      config: { auth: false },
    },
    {
      method: 'PUT',
      path: '/administrateur/modifier/:id',
      handler: 'administrateur.updateadministratorProfile',
      config: { auth: false },
    },
    {
      method: 'DELETE',
      path: '/administrateur/supprimer/:id',
      handler: 'administrateur.deleteadministratorProfile',
      config: { auth: false },
    },
  ],
};
