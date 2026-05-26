'use strict';

module.exports = {
  async createPaymentIntent(ctx) {
    try {
      const { rendezVousId, montant, devise } = ctx.request.body;
      const userAuthId = ctx.state.user.id;

      if (!rendezVousId || !montant) {
        return ctx.badRequest('rendezVousId et montant sont obligatoires.');
      }

      if (typeof montant !== 'number' || montant <= 0) {
        return ctx.badRequest('Le montant doit être un nombre positif.');
      }

      const result = await strapi.service('api::paiement.paiement').createPaymentIntent({
        rendezVousId,
        amount: montant,
        currency: devise || 'eur',
        userAuthId
      });

      ctx.send({ message: "Intention de paiement créée avec succès", result });
    } catch (err) {
      console.error("Erreur createPaymentIntent", err.message);
      ctx.badRequest(err.message);
    }
  },

  async webhook(ctx) {//nchuufou signature mwjouda wlee
    try {
      const signature = ctx.request.headers['stripe-signature'];

      if (!signature) {
        return ctx.badRequest('En-tête stripe-signature manquant.');
      }

      const result = await strapi.service('api::paiement.paiement').handleWebhook(
        ctx.request.rawBody,
        signature
      );

      ctx.send({ message: "Webhook traité avec succès", result });
    } catch (err) {
      console.error("Erreur webhook", err.message);
      ctx.badRequest(err.message);
    }
  },

  async getPaymentStatus(ctx) {
    try {
      const { rendezVousId } = ctx.params;
      const userAuthId = ctx.state.user.id;

      const payment = await strapi.service('api::paiement.paiement').getPaymentStatus(
        rendezVousId,
        userAuthId
      );

      ctx.send({ message: "Statut paiement récupéré", result: payment });
    } catch (err) {
      console.error("Erreur getPaymentStatus", err.message);
      ctx.badRequest(err.message);
    }
  },

  async confirmPayment(ctx) {
    try {
      const { rendezVousId } = ctx.params;
      const result = await strapi.service('api::paiement.paiement')._confirmManualPayment(rendezVousId);
      ctx.send({ message: "Paiement confirmé avec succès", result });
    } catch (err) {
      console.error("Erreur confirmPayment", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async find(ctx) {
    try {
      const userAuth = ctx.state.user;
      let filters = {};

      if (userAuth && userAuth.id) {
        // Chercher si c'est une réceptionniste
        const receptionist = await strapi.db.query('api::receptionniste.receptionniste').findOne({
          where: { user: userAuth.id },
          populate: ['categorie']
        });

        if (receptionist && receptionist.categorie) {
          console.log(`Filtrage des paiements pour la réceptionniste de la catégorie: ${receptionist.categorie.nom}`);
          filters = {
            rendez_vous: {
              docteur: { categorie: { id: receptionist.categorie.id } }
            }
          };
        }
      }

      const paiements = await strapi.entityService.findMany('api::paiement.paiement', {
        filters,
        populate: {
          rendez_vous: {
            populate: ['patient', 'docteur']
          }
        },
        sort: { createdAt: 'desc' }
      });

      ctx.send({ data: paiements });
    } catch (err) {
      console.error("Erreur find paiements", err.message);
      ctx.badRequest(err.message);
    }
  },
};
