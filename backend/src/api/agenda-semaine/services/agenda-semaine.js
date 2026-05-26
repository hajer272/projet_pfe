'use strict';

const JOURS = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

function dateOfDay(weekStartDate, index) {//pour calculer la date exacte a partir de startdate 
  const d = new Date(weekStartDate);
  d.setDate(d.getDate() + index);
  return d.toISOString().split('T')[0];
}

module.exports = {
  async createWeekAgenda({ weekStartDate, DoctorId }) { //methode pour creation de l'agenda
    const doctor = await strapi.db.query('api::docteur.docteur').findOne({
      where: { id: DoctorId },
    });

    if (!doctor) throw new Error(`Doctor ${DoctorId} introuvable.`);//doctor existe ou non

    // Assuming we create the weekagenda content type
    const agenda = await strapi.db.query('api::agenda-semaine.agenda-semaine').create({//creation  agenda (nestaaml nfs lkey l fl weekagenda w dayplan )
      data: {
        weekStartDate,
        status: 'Draft',
        doctor: DoctorId,
        publishedAt: null,
      },
      populate: ['doctor'],
    });

    const dayPlansCreated = [];//creation de liste vide au debut
    for (let i = 0; i < 7; i++) {//creation aut de 7 dayplan
      const jour = JOURS[i];
      const isWeekend = i >= 5;
      const dayPlan = await strapi.db.query('api::plan-journee.plan-journee').create({
        data: {
          dayOfWeek: jour,
          date: dateOfDay(weekStartDate, i),
          dayType: isWeekend ? 'Off' : 'normal',
          notes: '',
          week_agenda: agenda.id,
          publishedAt: new Date(),//mwjouda 5ater aandou dayplan par defaut draft
        },
      });
      dayPlansCreated.push(dayPlan);
    }

    return await strapi.db.query('api::agenda-semaine.agenda-semaine').findOne({
      where: { id: agenda.id },
      populate: {
        dayplans: {
          populate: { time_slots: true },//relation 
        },
        doctor: true,
      },
    });
  },

  async publishAgenda({ weekAgendaId }) {//fonction bech toncher l'agenda
    if (!weekAgendaId) throw new Error("ID de l'agenda manquant.");

    const agenda = await strapi.db.query('api::agenda-semaine.agenda-semaine').findOne({
      where: { id: weekAgendaId },
    });

    if (!agenda) throw new Error('weekagenda introuvable.');
    if (agenda.status === 'Published') throw new Error('Agenda déjà publié.');

    // 1. Publier l'agenda hebdomadaire lui-même
    const result = await strapi.db.query('api::agenda-semaine.agenda-semaine').update({
      where: { id: weekAgendaId },
      data: { 
        status: 'Published',
        publishedAt: new Date()
      },
      populate: {
        doctor: true,
        dayplans: {
          populate: { time_slots: true },
        },
      },
    });

    // 2. Publier tous les DayPlans (jours) rattachés à cet agenda
    await strapi.db.query('api::plan-journee.plan-journee').updateMany({
      where: { week_agenda: weekAgendaId },
      data: { publishedAt: new Date() }
    });

    // 3. Publier tous les TimeSlots (créneaux) rattachés aux jours de cet agenda
    await strapi.db.query('api::creneau-horaire.creneau-horaire').updateMany({
      where: { 
        dayplan: { 
          week_agenda: weekAgendaId 
        } 
      },
      data: { publishedAt: new Date() }
    });

    return result;
  },

  async getAvailableSlots({ DoctorId, date }) {//filtrage seulement lel tawee9it l'active
    const dayPlans = await strapi.db.query('api::plan-journee.plan-journee').findMany({
      where: {
        date,
        dayType: { $ne: 'Off' },//$ne yaani ne pas yaani hedha la 
        week_agenda: {
          status: 'Published',
          doctor: { id: DoctorId },
        },
      },
      populate: {//les relations
        time_slots: {
          where: { isActive: true },
          populate: { rendezvous: true },
        },
        week_agenda: {
          populate: ['doctor'],
        },
      },
    });
    return dayPlans;
  },

  async getDoctorAgenda({ DoctorId }) {//nejbed l'agenda 
    return await strapi.db.query('api::agenda-semaine.agenda-semaine').findMany({
      where: { doctor: { id: DoctorId } },
      populate: {
        dayplans: {
          populate: { time_slots: true },
        },
        doctor: true,
      },
    });
  },
};
