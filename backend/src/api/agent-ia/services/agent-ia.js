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
    // Exclure les créneaux déjà réservés (si un RDV existe et n'est pas annulé)
    if (s.rendez_vous && s.rendez_vous.statut_rendez_vous !== 'CANCELLED') return false;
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
Analyse la question de l'utilisateur et retourne UNIQUEMENT un objet JSON valide contenant l'intention détectée et les entités.

Format JSON attendu :
{
  "intent": "read_doctors" | "read_categories" | "read_appointments" | "read_statistiques" | "check_doctor_disponible" | "create_appointment" | "cancel_appointment" | "find_available_slot" | "navigate" | "general",
  "entities": {
    "doctor_nom": "nom du docteur si mentionné (ou null)",
    "categorie": "nom de la catégorie/spécialité médicale si mentionnée (ex: Cardiologie) (ou null)",
    "date": "date mentionnée au format YYYY-MM-DD (ou null)",
    "heure": "heure mentionnée au format HH:MM (ou null)"
  }
}

Règles d'intentions :
1. "read_doctors" : L'utilisateur veut la liste des médecins, recherche un médecin particulier ou recherche des médecins d'une spécialité/catégorie précise (ex: "liste des cardiologues", "docteurs en cardiologie"). Renseigne l'entité "categorie" ou "doctor_nom".
2. "read_categories" : L'utilisateur cherche les spécialités médicales disponibles ou décrit un symptôme/une douleur (ex: "j'ai mal au ventre", "problème de cœur", "fièvre") pour savoir quel spécialiste consulter.
3. "find_available_slot" : L'utilisateur demande les créneaux disponibles ou libres (ex: "créneaux libres", "voir les disponibilités").
4. "check_doctor_disponible" : L'utilisateur veut voir les disponibilités d'un docteur spécifique à une date précise.
5. "create_appointment" : L'utilisateur veut planifier, réserver ou prendre un rendez-vous.
6. "cancel_appointment" : L'utilisateur veut annuler un rendez-vous.
7. "general" : Salutations, questions diverses, remerciements, etc.`;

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
    const { intent, entities = {} } = intentData || {};
    const today = toLocalDateStr();

    switch (intent) {
      case 'read_doctors': {
        // Utiliser db.query pour garantir la lecture correcte via les tables de liaison
        const doctorFilters = {};
        if (entities.doctor_nom) {
          doctorFilters.nom = { $containsi: entities.doctor_nom };
        }
        let rawDoctors = await strapi.db.query('api::docteur.docteur').findMany({
          where: doctorFilters,
          populate: ['categorie'],
          limit: 50,
        });

        if (entities.categorie) {
          const searchCat = entities.categorie.toLowerCase().trim();
          rawDoctors = rawDoctors.filter(d => 
            d.categorie && d.categorie.nom && d.categorie.nom.toLowerCase().includes(searchCat)
          );
        }

        const doctorsFormatted = rawDoctors.map(d => ({
          nom: d.nom || '(nom non renseigné)',
          specialite: d.specialite || d.categorie?.nom || 'Médecine Générale',
          categorie: d.categorie?.nom || null,
          telephone: d.telephone || null,
          adresse: d.adresse || null,
        }));
        return { type: 'read_doctors', data: doctorsFormatted };
      }
      case 'read_categories': {
        // Requête inverse : charger les docteurs AVEC leur catégorie (plus fiable)
        const allDoctors = await strapi.db.query('api::docteur.docteur').findMany({
          populate: ['categorie'],
          limit: 50,
        });
        // Grouper par catégorie manuellement
        const categoriesMap = {};
        for (const d of allDoctors) {
          const catNom = d.categorie?.nom || 'Sans catégorie';
          if (!categoriesMap[catNom]) {
            categoriesMap[catNom] = {
              categorie: catNom,
              medecins: []
            };
          }
          categoriesMap[catNom].medecins.push({
            nom: d.nom || '(nom non renseigné)',
            specialite: d.specialite || catNom,
            telephone: d.telephone || null,
            adresse: d.adresse || null,
          });
        }
        // Ajouter aussi les catégories sans médecins
        const allCats = await strapi.db.query('api::categorie.categorie').findMany({
          select: ['nom', 'description'],
          limit: 20,
        });
        for (const cat of allCats) {
          if (!categoriesMap[cat.nom]) {
            categoriesMap[cat.nom] = { categorie: cat.nom, medecins: [] };
          }
        }
        const formatted = Object.values(categoriesMap);
        return { type: 'read_categories', data: formatted };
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
      case 'find_available_slot': {
        const dateStr = entities.date ?? toLocalDateStr();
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
        return { type: 'available_slots', data: { date: dateStr, slots, docteur: doctorNom } };
      }
      default:
        return null;
    }
  },

  async generateResponse(question, intentData, actionResult, conversationHistory = []) {
    const today = toLocalDateStr();
    
    // Formater le contexte de façon lisible et structurée
    let dataStr = "Aucune donnée disponible dans la base de données pour cette requête.";
    if (actionResult && actionResult.data) {
      const dataVal = actionResult.data;
      if (Array.isArray(dataVal)) {
        if (dataVal.length > 0) {
          dataStr = JSON.stringify(dataVal, null, 2);
        }
      } else if (dataVal && typeof dataVal === 'object' && Object.keys(dataVal).length > 0) {
        dataStr = JSON.stringify(dataVal, null, 2);
      }
    }

    const contextSection = `

=== DONNÉES RÉELLES DE LA BASE DE DONNÉES ===
Ces données sont les SEULES informations valides de l'application. N'utilise QUE ces données.
${dataStr}
=== FIN DES DONNÉES ===`;

    const systemContent = `Tu es l'Assistant IA d'une application de santé.
Tu réponds TOUJOURS en français, de façon claire et professionnelle.
Date d'aujourd'hui : ${today}.

RÈGLES ABSOLUES — NE JAMAIS ENFREINDRE :
1. Tu n'inventes JAMAIS de médecin, de spécialité, d'adresse, de téléphone, d'email ou de langue.
2. Si aucun médecin n'est présent dans les DONNÉES RÉELLES ci-dessous pour la catégorie/spécialité demandée (ou si la section indique "Aucune donnée disponible"), réponds simplement : "Aucun médecin disponible pour cette spécialité pour le moment".
3. Tu utilises UNIQUEMENT les informations présentes dans la section "DONNÉES RÉELLES" ci-dessous.
4. Ne complète JAMAIS les informations manquantes avec des données inventées.
5. Si une information (email, langues, etc.) n'est pas présente dans les données réelles, ne l'invente pas et ne la mentionne pas.

RÈGLES DE RÉPONSE :
- Salutations : Réponds poliment (ex: "Bonjour ! Comment puis-je vous aider ?").
- Symptômes : Trouve la spécialité médicale correspondante dans les données réelles uniquement.
- Prise de rendez-vous : Indique à l'utilisateur qu'il peut planifier via l'interface de l'application.
- Sois encourageant, empathique et professionnel.

${contextSection}`;

    const userContent = contextSection 
      ? `Question de l'utilisateur : ${question}`
      : question;

    const response = await axios.post(OPENROUTER_URL, {
      model: DEFAULT_MODEL,
      messages: [
        { role: 'system', content: systemContent },
        ...conversationHistory.slice(-4),
        { role: 'user', content: userContent },
      ],
      max_tokens: 400,
      temperature: 0.1,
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
    const results = await strapi.entityService.findMany('api::session-ia.session-ia', {
      filters: { user: userId },
      sort: { createdAt: 'desc' },
      fields: ['id', 'identifiant_session', 'titre', 'createdAt'],
    });
    return results.map(r => ({
      id: r.id,
      sessionId: r.identifiant_session,
      title: r.titre,
      createdAt: r.createdAt
    }));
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
