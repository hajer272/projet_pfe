
module.exports = {
    routes: [
        {
            method: 'POST',
            path:'/dayplans',
            handler: 'dayplan.create',
            config: {
                auth: false,
                policies:['global::authMiddleware', 'global::isDoctor']
            }
        },
    {
      method: 'GET',
      path: '/dayplans',
      handler: 'dayplan.getByDate',
      config: {
        auth: false,
        policies: ['global::authMiddleware', 'global::isDoctor']
      }
    },
    ]
}
