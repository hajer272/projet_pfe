'use strict';

const axios = require('axios');

const OPENROUTER_URL = 'https://openrouter.ai/api/v1/chat/completions';
const DEFAULT_MODEL = 'google/gemini-2.5-flash';
const INTENT_MODEL = 'google/gemini-2.5-flash';

const normalizeHeure = (t) => {
  if (!t) return null;
  return t.replace(/[hH]/, ':').replace(/^(\d):/, '0$1:').substring(0, 5);
};

const toLocalDateStr = (d = new Date()) => {
  const y = d.getFullYear();
  const mo = String(d.getMonth() + 1).padStart(2, '0');
  const da = String(d.getDate()).padStart(2, '0');
  return `${y}-${mo}-${da}`;
};

const loadAvailableSlots = async (strapi, { dateStr = null, doctorId = null } = {}) => {
  const dayPlanFilter = {};
  if (dateStr) {
    dayPlanFilter.date = { $eq: dateStr };
    dayPlanFilter.type_journee = { $ne: 'Repos' };
  } else {
    dayPlanFilter.type_journee = { $ne: 'Repos' };
  }

  const slots = await strapi.entityService.findMany('api::creneau-horaire.creneau-horaire', {
    fields: ['id', 'heure_debut', 'heure_fin', 'est_actif'],
    filters: { est_actif: true },
    populate: {
      rendez_vous: { fields: ['id', 'statut_rendez_vous'] },
      plan_journee: {
        fields: ['id', 'date', 'jour_semaine', 'type_journee'],
        filters: dayPlanFilter,
        populate: {
          agenda_semaine: {
            fields: ['id', 'date_debut_semaine', 'statut'],
            populate: {
              docteur: { fields: ['id', 'nom', 'specialite', 'adresse', 'telephone'] },
            },
          },
        },
      },
    },
    limit: 200,
  });

  const available = slots.filter(s => {
    if (!s.plan_journee) return false;
    if (s.plan_journee.type_journee === 'Repos') return false;
    if (dateStr && s.plan_journee.date !== dateStr) return false;
    if (s.rendez_vous && s.rendez_vous.statut_rendez_vous !== 'ANNULE') return false;
    if (doctorId) {
      const slotDoctorId = s.plan_journee?.agenda_semaine?.docteur?.id;
      if (slotDoctorId && slotDoctorId !== doctorId) return false;
    }
    return true;
  });

  return available.map(s => ({
    id: s.id,
    debut: s.heure_debut,
    fin: s.heure_fin,
    date: s.plan_journee?.date ?? null,
    jour: s.plan_journee?.date ? new Date(s.plan_journee.date).toLocaleDateString('fr-FR', { weekday: 'long' }) : null,
    type_journee: s.plan_journee?.type_journee ?? null,
    docteur: s.plan_journee?.agenda_semaine?.docteur?.nom ?? 'Non assigné',
    docteur_id: s.plan_journee?.agenda_semaine?.docteur?.id ?? null,
    telephone: s.plan_journee?.agenda_semaine?.docteur?.telephone ?? null,
    specialite: s.plan_journee?.agenda_semaine?.docteur?.specialite ?? null,
    adresse: s.plan_journee?.agenda_semaine?.docteur?.adresse ?? null,
  }));
};

module.exports = ({ strapi }) => ({
  async analyzeIntent(question, conversationHistory = []) {
    const lowerQ = question.toLowerCase().trim();
    const greetings = ['bonjour', 'salut', 'coucou', 'hello', 'merci', 'ok', 'oui', 'non', 'qui es-tu'];
    if (question.length < 20 && greetings.some(g => lowerQ.includes(g))) {
      return { intent: 'general', entities: {}, confirmation_needed: false, message_to_user: '' };
    }

    const today = toLocalDateStr();
    const systemPrompt = `Tu es un assistant intelligent pour une application de santé.
Analyse la question et retourne UNIQUEMENT un objet JSON valide.
La date d'aujourd'hui est : ${today}.

IMPORTANT :
- Si l'utilisateur décrit un symptôme, une douleur ou un état de santé (ex: mal de ventre, douleur, problème de cœur, grossesse, fièvre), utilise l'intention "read_categories" pour qu'on puisse lui proposer la bonne spécialité médicale.
- Extraits le nom du docteur si mentionné (doctor_nom).
Intentions : read_doctors, read_categories, read_appointments, read_statistiques, check_doctor_disponible, create_appointment, cancel_appointment, find_available_slot, navigate, general.`;

    const response = await axios.post(
      OPENROUTER_URL,
      {
        model: INTENT_MODEL,
        response_format: { type: "json_object" },
        messages: [
          { role: 'system', content: systemPrompt },
          ...conversationHistory.slice(-2),
          { role: 'user', content: question },
        ],
        max_tokens: 150,
        temperature: 0.1,
      },
      {
        headers: {
          Authorization: `Bearer ${process.env.OPENROUTER_API_KEY}`,
          'Content-Type': 'application/json',
          'HTTP-Referer': process.env.APP_URL || 'http://192.168.1.12:1337/api',
          'X-Title': 'Strapi AI Agent',
        },
        timeout: 15000,
      }
    );

    const choice = response.data.choices[0];
    const raw = choice.message.content ?? choice.message.reasoning_details?.[0]?.text ?? '{}';

    try {
      const clean = raw.replace(/```json|```/g, '').trim();
      return JSON.parse(clean);
    } catch {
      return { intent: 'general', entities: {}, confirmation_needed: false, message_to_user: '' };
    }
  },

  async executeAction(intentData, userId) {
    const { intent, entities } = intentData;
    const today = toLocalDateStr();

    switch (intent) {
      case 'read_doctors': {
        const filters = {};
        if (entities.doctor_nom) filters.nom = { $containsi: entities.doctor_nom };
        const data = await strapi.entityService.findMany('api::docteur.docteur', {
          fields: ['id', 'nom', 'adresse', 'telephone', 'specialite'],
          filters,
          populate: { categorie: { fields: ['id', 'nom'] } },
          limit: 20,
        });
        return { type: 'read_doctors', data };
      }
      case 'read_categories': {
        const data = await strapi.entityService.findMany('api::categorie.categorie', {
          fields: ['id', 'nom', 'description'],
          populate: { docteurs: { fields: ['id', 'nom', 'specialite', 'telephone'] } },
          limit: 20,
        });
        return { type: 'read_categories', data };
      }
      case 'read_appointments': {
        const filters = {};
        if (userId) filters.patient = { user: userId };
        const data = await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
          fields: ['id', 'date_rendez_vous', 'type', 'statut_rendez_vous'],
          filters,
          limit: 10,
        });
        return { type: 'read_appointments', data };
      }
      case 'check_doctor_disponible': {
        const dateStr = entities.date ?? today;
        let doctorId = null;
        let doctorNom = entities.doctor_nom ?? null;
        if (entities.doctor_nom) {
          const doctors = await strapi.entityService.findMany('api::docteur.docteur', {
            fields: ['id', 'nom'],
            filters: { nom: { $containsi: entities.doctor_nom } },
            limit: 1,
          });
          if (doctors.length > 0) {
            doctorId = doctors[0].id;
            doctorNom = doctors[0].nom;
          }
        }
        const slots = await loadAvailableSlots(strapi, { dateStr, doctorId });
        return { type: 'doctor_disponible', data: { date: dateStr, slots, docteur: doctorNom } };
      }
      default:
        return null;
    }
  },

  async generateResponse(question, intentData, actionResult, conversationHistory = []) {
    const today = toLocalDateStr();
    const systemContent = `Tu es l'Assistant IA, un assistant médical intelligent et bienveillant pour notre application de santé.
Tu réponds TOUJOURS en français, de façon claire, chaleureuse et professionnelle.
Ne te donne JAMAIS de nom de marque ou de robot spécifique (comme MedBot ou autre). Réfère-toi à toi-même uniquement sous le nom de "l'Assistant IA".

Date d'aujourd'hui : ${today}.

Règles de réponse cruciales :
1. Salutations : Si l'utilisateur te dit bonjour ou te salue, réponds poliment et chaleureusement (ex: "Bonjour ! Comment puis-je vous aider aujourd'hui ?").
2. Utilisation des données réelles de la base de données : Base tes réponses uniquement sur les informations réelles issues de l'application (médecins, catégories) passées dans les données disponibles. N'invente jamais de médecins ou de catégories imaginaires.
3. Correspondance des symptômes : Si l'utilisateur te décrit un symptôme ou un état (ex: mal de ventre, douleur, anxiété, grossesse, problème cardiaque), trouve la catégorie médicale correspondante dans les données réelles et dis-lui : "Vous pouvez consulter la catégorie [Nom de la catégorie] qui contient les médecins [Nom des médecins associés avec leurs détails]...".
4. Prise de rendez-vous : Explique-lui qu'il peut planifier un rendez-vous ou voir les créneaux libres via l'interface de l'application.

Sois toujours encourageant, empathique et professionnel.`;
    let contextMessage = actionResult && actionResult.data 
      ? JSON.stringify(actionResult.data) 
      : null;
    const userContent = contextMessage 
      ? `Question : ${question}\n\nDonnées disponibles : ${contextMessage}`
      : question;

    const response = await axios.post(OPENROUTER_URL, {
      model: DEFAULT_MODEL,
      messages: [
        { role: 'system', content: systemContent },
        ...conversationHistory.slice(-4),
        { role: 'user', content: userContent },
      ],
      max_tokens: 300,
      temperature: 0.7,
    }, {
      headers: {
        Authorization: `Bearer ${process.env.OPENROUTER_API_KEY}`,
        'Content-Type': 'application/json',
        'HTTP-Referer': process.env.APP_URL || 'http://192.168.1.12:1337/api',
        'X-Title': 'Strapi AI Agent',
      },
      timeout: 30000,
    });

    const choice = response.data.choices[0];
    const replyText = choice.message.content || choice.message.reasoning || choice.message.reasoning_details?.[0]?.text || "Désolé, je n'ai pas pu générer de réponse.";

    return {
      reply: replyText,
      model: response.data.model,
      tokensUsed: response.data.usage?.total_tokens ?? 0,
    };
  },

  async saveConversation({ sessionId, question, answer, actionResult, model, tokensUsed, userId }) {
    try {
      let session = await strapi.db.query('api::session-ia.session-ia').findOne({
        where: { identifiant_session: sessionId },
      });

      if (!session) {
        session = await strapi.entityService.create('api::session-ia.session-ia', {
          data: {
            identifiant_session: sessionId,
            titre: question.substring(0, 50) + (question.length > 50 ? '...' : ''),
            user: userId || undefined,
            publishedAt: new Date().toISOString(),
          },
        });
      }

      await strapi.entityService.create('api::conversation-ia.conversation-ia', {
        data: {
          identifiant_session: sessionId,
          question,
          reponse: answer,
          contexte_base_donnees_utilise: !!actionResult,
          type_contexte: actionResult?.type ?? 'none',
          modele: model,
          jetons_utilises: tokensUsed,
          user: userId || undefined,
          session_ia: session.id,
          publishedAt: new Date().toISOString(),
        },
      });
    } catch (err) {
      strapi.log.error('[agent-ia] Save error:', err.message);
    }
  },

  async getSessions(userId) {
    if (!userId) return [];
    return await strapi.entityService.findMany('api::session-ia.session-ia', {
      filters: { user: userId },
      sort: { createdAt: 'desc' },
      fields: ['id', 'identifiant_session', 'titre', 'createdAt'],
    });
  },

  async processChat({ question, conversationHistory, sessionId, userId }) {
    let intentData;
    try {
      intentData = await this.analyzeIntent(question, conversationHistory);
    } catch (err) {
      strapi.log.error('[agent-ia] Intent analysis error:', err.response?.data || err.message);
      intentData = { intent: 'general', entities: {} };
    }

    let actionResult = null;
    if (intentData.intent !== 'general' && intentData.intent !== 'navigate') {
      try {
        actionResult = await this.executeAction(intentData, userId);
      } catch (err) {
        strapi.log.error('[agent-ia] Action execution error:', err.message);
        actionResult = { type: 'error', message: err.message };
      }
    }

    let result;
    try {
      result = await this.generateResponse(question, intentData, actionResult, conversationHistory);
    } catch (err) {
      strapi.log.error('[agent-ia] Response generation error:', err.response?.data || err.message);
      result = { reply: "Désolé, je rencontre une erreur de connexion (OpenRouter).", model: DEFAULT_MODEL, tokensUsed: 0 };
    }

    this.saveConversation({
      sessionId,
      question,
      answer: result.reply,
      actionResult,
      model: result.model,
      tokensUsed: result.tokensUsed,
      userId,
    });

    return { ...result, intent: intentData.intent, identifiant_session: sessionId };
  },
});
