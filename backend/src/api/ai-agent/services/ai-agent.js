'use strict';


const axios = require('axios');
const patient = require('../../patient/controllers/patient');

const OPENROUTER_URL = 'https://openrouter.ai/api/v1/chat/completions';
const DEFAULT_MODEL = 'openrouter/auto';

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
    dayPlanFilter.dayType = { $ne: 'Off' };
  } else {
    dayPlanFilter.dayType = { $ne: 'Off' };
  }

  const slots = await strapi.entityService.findMany('api::time-slot.time-slot', {
    fields: ['id', 'startTime', 'endTime', 'isActive'],
    filters: { isActive: true },
    populate: {
      rendez_vous: { fields: ['id', 'statu'] },
      day_plan: {
        fields: ['id', 'date', 'dayOfWeek', 'dayType'],
        filters: dayPlanFilter,
        populate: {
          week_agenda: {
            fields: ['id', 'weekStartDate', 'status'],
            populate: {
              doctor: { fields: ['id', 'nom', 'speciality','address','phone'] },
            },
          },
        },
      },
    },
    limit: 200,
  });

  const available = slots.filter(s => {
    if (!s.day_plan) return false;
    if (s.day_plan.dayType === 'Off') return false;
    if (dateStr && s.day_plan.date !== dateStr) return false;
    if (s.rendez_vous && s.rendez_vous.statu !== 'cancelled') return false;
    if (doctorId) {
      const slotDoctorId = s.day_plan?.week_agenda?.doctor?.id;
      if (slotDoctorId && slotDoctorId !== doctorId) return false;
    }
    return true;
  });

  return available.map(s => ({
    id: s.id,
    debut: s.startTime,
    fin: s.endTime,
    date: s.day_plan?.date ?? null,
    jour: s.day_plan?.date ? new Date(s.day_plan.date).toLocaleDateString('fr-FR', { weekday: 'long' }) : null,
    dayType: s.day_plan?.dayType ?? null,
    doctor: s.day_plan?.week_agenda?.doctor?.nom ?? 'Non assigné',
    doctor_id: s.day_plan?.week_agenda?.doctor?.id ?? null,
    phone: s.day_plan?.week_agenda?.doctor?.phone ?? null,
    speciality: s.day_plan?.week_agenda?.doctor?.speciality ?? null,
    address: s.day_plan?.week_agenda?.doctor?.address ?? null,
  }));
};

module.exports = ({ strapi }) => ({

  async analyzeIntent(question, conversationHistory = []) {
    const today = toLocalDateStr();
    const systemPrompt = `Tu es un assistant intelligent pour une application de santé.
Analyse la question et retourne UNIQUEMENT un objet JSON valide.
La date d'aujourd'hui est : ${today}.

IMPORTANT : extrais le nom du docteur si mentionné (doctor_nom).
Intentions : read_doctors, read_categories, read_appointments, read_statistiques, check_doctor_disponible, create_appointment, cancel_appointment, find_available_slot, navigate, general.`;

    const response = await axios.post(
      OPENROUTER_URL,
      {
        model: DEFAULT_MODEL,
        messages: [
          { role: 'system', content: systemPrompt },
          ...conversationHistory.slice(-6),
          { role: 'user', content: question },
        ],
        max_tokens: 500,
        temperature: 0.2,
      },
      {
        headers: {
          Authorization: `Bearer ${process.env.OPENROUTER_API_KEY}`,
          'Content-Type': 'application/json',
          'HTTP-Referer': process.env.APP_URL || 'http://192.168.1.12:1337/api',
          'X-Title': 'Strapi AI Agent',
        },
        timeout: 30000,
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
        const data = await strapi.entityService.findMany('api::doctor.doctor', {
          fields: ['id', 'nom', 'address', 'phone', 'speciality'],
          filters,
          limit: 20,
        });
        return { type: 'read_doctors', data };
      }
      case 'read_categories': {
        const data = await strapi.entityService.findMany('api::category.category', {
          fields: ['id', 'name', 'description'],
          limit: 20,
        });
        return { type: 'read_categories', data };
      }
      case 'read_appointments': {
        const filters = {};
        if (userId) filters.patient = { user: userId };
        const data = await strapi.entityService.findMany('api::appointment.appointment', {
          fields: ['id', 'appointmentDate', 'type', 'appointmentStatus'],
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
          const doctors = await strapi.entityService.findMany('api::doctor.doctor', {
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
        return { type: 'doctor_disponible', data: { date: dateStr, slots, doctor: doctorNom } };
      }
      default:
        return null;
    }
  },

  async generateResponse(question, intentData, actionResult, conversationHistory = []) {
    const today = toLocalDateStr();
    const systemContent = `Tu es un assistant médical intelligent. Réponds en français de façon concise. Date: ${today}.`;
    let contextMessage = actionResult ? JSON.stringify(actionResult.data || actionResult) : 'Aucune donnée.';
    const userContent = `Question : ${question}\n\nDonnées : ${contextMessage}`;

    const response = await axios.post(OPENROUTER_URL, {
      model: DEFAULT_MODEL,
      messages: [
        { role: 'system', content: systemContent },
        ...conversationHistory.slice(-6),
        { role: 'user', content: userContent },
      ],
      max_tokens: 1024,
      temperature: 0.7,
    }, {
      headers: {
        Authorization: `Bearer ${process.env.OPENROUTER_API_KEY}`,
        'Content-Type': 'application/json',
      },
      timeout: 30000,
    });

    return {
      reply: response.data.choices[0].message.content,
      model: response.data.model,
      tokensUsed: response.data.usage?.total_tokens ?? 0,
    };
  },

  async saveConversation({ sessionId, question, answer, actionResult, model, tokensUsed, userId }) {
    try {
      let session = await strapi.db.query('api::ai-session.ai-session').findOne({
        where: { sessionId },
      });

      if (!session) {
        session = await strapi.entityService.create('api::ai-session.ai-session', {
          data: {
            sessionId,
            title: question.substring(0, 50) + (question.length > 50 ? '...' : ''),
            user: userId || undefined,
            publishedAt: new Date().toISOString(),
          },
        });
      }

      await strapi.entityService.create('api::ai-conversation.ai-conversation', {
        data: {
          sessionId,
          question,
          answer,
          usedDatabaseContext: !!actionResult,
          contextType: actionResult?.type ?? 'none',
          model,
          tokensUsed,
          user: userId || undefined,
          ai_session: session.id,
          publishedAt: new Date().toISOString(),
        },
      });
    } catch (err) {
      strapi.log.error('[ai-agent] Save error:', err.message);
    }
  },

  async getSessions(userId) {
    if (!userId) return [];
    return await strapi.entityService.findMany('api::ai-session.ai-session', {
      filters: { user: userId },
      sort: { createdAt: 'desc' },
      fields: ['id', 'sessionId', 'title', 'createdAt'],
    });
  },

  async processChat({ question, conversationHistory, sessionId, userId }) {
    let intentData;
    try {
      intentData = await this.analyzeIntent(question, conversationHistory);
    } catch {
      intentData = { intent: 'general', entities: {} };
    }

    let actionResult = null;
    if (intentData.intent !== 'general' && intentData.intent !== 'navigate') {
      try {
        actionResult = await this.executeAction(intentData, userId);
      } catch (err) {
        actionResult = { type: 'error', message: err.message };
      }
    }

    let result;
    try {
      result = await this.generateResponse(question, intentData, actionResult, conversationHistory);
    } catch (err) {
      result = { reply: "Erreur technique.", model: DEFAULT_MODEL, tokensUsed: 0 };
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

    return { ...result, intent: intentData.intent, sessionId };
  },
});