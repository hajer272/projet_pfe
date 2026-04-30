'use strict';

const { v4: uuidv4 } = require('uuid');

module.exports = {

  async chat(ctx) {
    const { question, conversationHistory = [], sessionId } = ctx.request.body;

    if (!question?.trim()) {
      return ctx.badRequest('Le champ "question" est requis.');
    }
    if (question.length > 2000) {
      return ctx.badRequest('La question ne peut pas dépasser 2000 caractères.');
    }

    try {
      const result = await strapi
        .service('api::ai-agent.ai-agent')
        .processChat({
          question: question.trim(),
          conversationHistory,
          sessionId: sessionId || uuidv4(),
          userId: ctx.state.user?.id ?? null,
        });

      ctx.body = result;
    } catch (error) {
      strapi.log.error('[ai-agent] Controller error:', error.message);
      if (error.response?.status === 429) {
        return ctx.tooManyRequests('Quota API dépassé. Réessayez dans quelques instants.');
      }
      return ctx.internalServerError('Erreur lors du traitement par l\'agent IA.');
    }
  },

  async history(ctx) {
    const { sessionId } = ctx.params;
    const userId = ctx.state.user?.id;

    if (!sessionId) return ctx.badRequest('sessionId requis.');
    if (!userId) return ctx.unauthorized('Veuillez vous connecter.');

    const conversations = await strapi.entityService.findMany(
      'api::ai-conversation.ai-conversation',
      {
        filters: { 
          sessionId,
          user: userId
        },
        fields: ['question', 'answer', 'contextType', 'createdAt'],
        sort: { createdAt: 'asc' },
        limit: 50,
      }
    );

    ctx.body = { data: conversations };
  },

  async sessions(ctx) {
    const userId = ctx.state.user?.id;
    if (!userId) return ctx.unauthorized('Veuillez vous connecter.');
    try {
      const sessions = await strapi.service('api::ai-agent.ai-agent').getSessions(userId);
      ctx.body = { data: sessions };
    } catch (error) {
      ctx.internalServerError('Erreur lors de la récupération des sessions.');
    }
  },
};