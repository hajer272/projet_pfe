'use strict';

const Stripe = require('stripe');

module.exports = {
  async createPaymentIntent({ rendezVousId, amount, currency = 'dt', userAuthId }) {
    const stripe = Stripe(process.env.STRIPE_SECRET_KEY);

    // Récupérer le profil patient lié à l'utilisateur authentifié
    const profil = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });

    if (!profil) throw new Error('Profil patient introuvable.');

    // Récupérer le rendez-vous
    const rdv = await strapi.db.query('api::rendez-vous.rendez-vous').findOne({
      where: { id: rendezVousId },
      populate: ['patient']
    });

    if (!rdv) throw new Error('Rendez-vous introuvable.');
    
    // Vérifier si le rendez-vous appartient bien au patient
    if (rdv.patient?.id !== profil.id) {
      throw new Error('Accès non autorisé à ce rendez-vous.');
    }

    if (rdv.statut_rendez_vous === 'ANNULE') {
      throw new Error('Impossible de payer un rendez-vous annulé.');
    }

    // Créer l'intention de paiement Stripe
    const paymentIntent = await stripe.paymentIntents.create({
      amount: Math.round(amount * 100), // Conversion en centimes
      currency,
      metadata: {
        rId: String(rendezVousId),
        userId: String(userAuthId),
      },
    });

    // Enregistrer le paiement en attente dans la base de données
    await strapi.entityService.create('api::paiement.paiement', {
      data: {
        amount: Number(amount),
        currency: currency,
        statut: 'EN_ATTENTE',
        stripe_identifiant_paiement: paymentIntent.id,
        rendez_vous: rendezVousId,
        publishedAt: new Date(),
      },
    });

    return {
      clientSecret: paymentIntent.client_secret,
      paymentIntentId: paymentIntent.id,
    };
  },

  async handleWebhook(rawBody, signature) {//handlewebhook est une fonction qui gère les événements de webhook Stripe. Elle vérifie la signature du webhook, traite les événements de paiement réussi et échoué, et met à jour le statut des paiements et des rendez-vous en conséquence.
    const stripe = Stripe(process.env.STRIPE_SECRET_KEY);
    let event;

    try {
      event = stripe.webhooks.constructEvent(
        rawBody,
        signature,//id de user
        process.env.STRIPE_WEBHOOK_SECRET
      );
    } catch (err) {
      throw new Error(`Webhook signature invalide : ${err.message}`);
    }

    if (event.type === 'payment_intent.succeeded') {
      const intent = event.data.object;
      const rendezVousId = intent.metadata.rId;
      await this._markPaymentSucceeded(intent.id, rendezVousId);
    } else if (event.type === 'payment_intent.payment_failed') {
      const intent = event.data.object;
      await this._markPaymentFailed(intent.id);
    }

    return { received: true };
  },

  async getPaymentStatus(rendezVousId, userAuthId) {
    const patient = await strapi.db.query('api::patient.patient').findOne({
      where: { user: userAuthId }
    });

    if (!patient) throw new Error('Profil patient introuvable.');

    const payments = await strapi.db.query('api::paiement.paiement').findMany({
      where: { rendez_vous: rendezVousId },
      orderBy: { createdAt: 'desc' },
      limit: 1,
    });

    return payments[0] || null;
  },

  async _markPaymentSucceeded(paymentIntentId, appointmentId) {
    const payments = await strapi.db.query('api::paiement.paiement').findMany({
      where: { stripe_identifiant_paiement: paymentIntentId },
    });

    if (payments.length > 0) {
      await strapi.db.query('api::paiement.paiement').update({
        where: { id: payments[0].id },
        data: { statut: 'REUSSI' },
      });
    }

    if (appointmentId) {
      await strapi.db.query('api::rendez-vous.rendez-vous').update({
        where: { id: Number(appointmentId) },
        data: { 
          statut_rendez_vous: 'CONFIRMED',
          statut_paiement: 'paid'
        },
      });
    }
  },

  async _markPaymentFailed(paymentIntentId) {
    const payments = await strapi.db.query('api::paiement.paiement').findMany({
      where: { stripe_identifiant_paiement: paymentIntentId },
    });

    if (payments.length > 0) {
      await strapi.db.query('api::paiement.paiement').update({
        where: { id: payments[0].id },
        data: { statut: 'ECHOUE' },
      });
    }
  },

  async _confirmManualPayment(rendezVousId) {
    // 1. Mettre à jour le rendez-vous
    await strapi.db.query('api::rendez-vous.rendez-vous').update({
      where: { id: Number(rendezVousId) },
      data: { 
        statut_paiement: 'paid'
      },
    });

    // 2. Mettre à jour l'entrée de paiement la plus récente pour ce RDV
    const payments = await strapi.db.query('api::paiement.paiement').findMany({
      where: { rendez_vous: Number(rendezVousId) },
      orderBy: { createdAt: 'desc' },
      limit: 1,
    });

    if (payments.length > 0) {
      await strapi.db.query('api::paiement.paiement').update({
        where: { id: payments[0].id },
        data: { statut: 'REUSSI' },
      });
    }

    return { success: true };
  }
};
