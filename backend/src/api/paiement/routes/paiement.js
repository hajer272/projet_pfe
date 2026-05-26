'use strict';

module.exports = {
  routes: [
    {
      method: 'POST',
      path: '/paiements/creer-intention',
      handler: 'paiement.createPaymentIntent',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
       
      },
    },
    {
      method: 'POST',
      path: '/paiements/webhook',//pas de authmidd avec webhook 5atr ytblokee 
      handler: 'paiement.webhook',
      config: {
        auth: false,
      },
    },
    {
      method: 'GET',
      path: '/paiements/statut/:rendezVousId',
      handler: 'paiement.getPaymentStatus',
      config: {
        auth: {
          scope: ['authenticated']
        },
      },
    },
    {
      method: 'GET',
      path: '/paiements',
      handler: 'paiement.find',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
    {
      method: 'PUT',
      path: '/paiements/confirmer/:rendezVousId',
      handler: 'paiement.confirmPayment',
      config: {
        auth: false,
        policies: ['global::authMiddleware'],
      },
    },
  ],
};
