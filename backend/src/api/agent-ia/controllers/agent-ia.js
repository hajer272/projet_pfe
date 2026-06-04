'use strict';

const { v4: uuidv4 } = require('uuid');

module.exports = {

  async chat(ctx) {
    const { question, conversationHistory = [], identifiant_session, sessionId } = ctx.request.body;

    if (!question?.trim()) {
      return ctx.badRequest('Le champ "question" est requis.');
    }
    if (question.length > 2000) {
      return ctx.badRequest('La question ne peut pas dépasser 2000 caractères.');
    }

    try {
      const result = await strapi
        .service('api::agent-ia.agent-ia')
        .processChat({
          question: question.trim(),
          conversationHistory,
          sessionId: identifiant_session || sessionId || uuidv4(),
          userId: ctx.state.user?.id ?? null,
        });

      ctx.body = result;
    } catch (error) {
      strapi.log.error('[agent-ia] Controller error:', error.message);
      if (error.response?.status === 429) {
        return ctx.tooManyRequests('Quota API dépassé. Réessayez dans quelques instants.');
      }
      return ctx.internalServerError('Erreur lors du traitement par l\'agent IA.');
    }
  },

  async history(ctx) {
    const { identifiantSession } = ctx.params;
    const userId = ctx.state.user?.id;

    if (!identifiantSession) return ctx.badRequest('identifiantSession requis.');
    if (!userId) return ctx.unauthorized('Veuillez vous connecter.');

    const conversations = await strapi.entityService.findMany(
      'api::conversation-ia.conversation-ia',
      {
        filters: { 
          identifiant_session: identifiantSession,
          user: userId
        },
        fields: ['question', 'reponse', 'type_contexte', 'createdAt'],
        sort: { createdAt: 'asc' },
        limit: 50,
      }
    );

    const formatted = conversations.map(c => ({
      question: c.question,
      answer: c.reponse,
      contextType: c.type_contexte,
      createdAt: c.createdAt,
    }));

    ctx.body = { data: formatted };
  },

  async sessions(ctx) {
    const userId = ctx.state.user?.id;
    if (!userId) return ctx.unauthorized('Veuillez vous connecter.');
    try {
      const sessions = await strapi.service('api::agent-ia.agent-ia').getSessions(userId);
      ctx.body = { data: sessions };
    } catch (error) {
      ctx.internalServerError('Erreur lors de la récupération des sessions.');
    }
  },
};
