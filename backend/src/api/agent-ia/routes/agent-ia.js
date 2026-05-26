'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/agent-ia/chat',
      handler: 'agent-ia.chat',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
        middlewares: [],
      },
    },
    {
      method: 'GET',
      path: '/agent-ia/historique/:identifiantSession',
      handler: 'agent-ia.history',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
        middlewares: [],
      },
    },
    {
      method: 'GET',
      path: '/agent-ia/sessions',
      handler: 'agent-ia.sessions',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
        middlewares: [],
      },
    },
  ],
};
