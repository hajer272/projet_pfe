'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/ai-agent/chat',
      handler: 'ai-agent.chat',
      config: {
        policies: [],
        middlewares: [],
      },
    },
    {
      method: 'GET',
      path: '/ai-agent/history/:sessionId',
      handler: 'ai-agent.history',
      config: {
        policies: [],
        middlewares: [],
      },
    },
    {
      method: 'GET',
      path: '/ai-agent/sessions',
      handler: 'ai-agent.sessions',
      config: {
        policies: [],
        middlewares: [],
      },
    },
  ],
};