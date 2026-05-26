'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

const mapDayToEnglish = (day) => {
  const map = {
    'Lundi': 'Monday',
    'Mardi': 'Tuesday',
    'Mercredi': 'Wednesday',
    'Jeudi': 'Thursday',
    'Vendredi': 'Friday',
    'Samedi': 'Saturday',
    'Dimanche': 'Sunday'
  };
  return map[day] || day;
};

const mapTypeToEnglish = (type) => {
  const map = {
    'normal': 'normal',
    'Garde': 'OnCall',
    'Repos': 'Off'
  };
  return map[type] || type;
};

module.exports = createCoreController('api::docteur.docteur', ({ strapi }) => ({

  async getAllDoctors(ctx) {
    try {
      const userAuth = ctx.state.user;
      let categoryId = ctx.query.categoryId; // On accepte le filtrage par query param

      if (!categoryId && userAuth && userAuth.id) {
        console.log("DEBUG: getAllDoctors - User Role:", userAuth.user_role);
        // Si c'est une réceptionniste, on récupère sa catégorie
        const receptionist = await strapi.db.query('api::receptionniste.receptionniste').findOne({
          where: { user: userAuth.id },
          populate: ['categorie']
        });

        if (receptionist && receptionist.categorie) {
          categoryId = receptionist.categorie.id;
          console.log("DEBUG: getAllDoctors - Filtering by Receptionist Category:", categoryId);
        }
      }

      const result = await strapi.service('api::docteur.docteur').getDoctors(categoryId);
      console.log("DEBUG: getAllDoctors - Final count returned:", result.length);
      ctx.send(result);
    } catch (err) {
      console.error("Erreur getAllDoctors:", err);
      ctx.badRequest(err.message);
    }
  },

  async getMyProfile(ctx) {
    try {
      const userAuth = ctx.state.user;
      if (!userAuth) return ctx.unauthorized('Utilisateur non identifié');

      const userId = userAuth.id;
      const userDocId = userAuth.documentId;
      console.log(`DEBUG: getMyProfile - Request for User ${userId} (${userDocId})`);

      let doctors = await strapi.entityService.findMany('api::docteur.docteur', {
        filters: { user: { id: userId } },
        status: 'any',
        populate: {
          user: true,
          categorie: true,
          agendas_semaine: {
            sort: { id: 'desc' },
            populate: {
              plans_journee: {
                populate: ['creneaux_horaires']
              }
            }
          }
        },
      });

      if ((!doctors || doctors.length === 0) && userDocId) {
        console.log(`DEBUG: getMyProfile - Fallback by documentId`);
        doctors = await strapi.entityService.findMany('api::docteur.docteur', {
          filters: { user: { documentId: userDocId } },
          status: 'any',
          populate: {
            user: true,
            categorie: true,
            agendas_semaine: {
              sort: { id: 'desc' },
              populate: {
                plans_journee: {
                  populate: ['creneaux_horaires']
                }
              }
            }
          },
        });
      }

      if (!doctors || doctors.length === 0) return ctx.notFound('Profil docteur introuvable');
      
      const doctor = doctors[0];
      console.log(`DEBUG: getMyProfile - Doctor Found ID: ${doctor.id}`);
      // RÉCUPÉRATION MANUELLE : Pour contourner les bugs de population de Strapi v5
      const allAgendas = await strapi.db.query('api::agenda-semaine.agenda-semaine').findMany({
        where: { docteur: doctor.id },
        orderBy: { id: 'desc' }
      });

      if (allAgendas && allAgendas.length > 0) {
        doctor.weekagendas = [];
        for (const agenda of allAgendas) {
          const formattedAgenda = { 
            ...agenda,
            weekStartDate: agenda.date_debut_semaine 
          };
          
          // Récupération manuelle des jours pour cet agenda
          const plans = await strapi.db.query('api::plan-journee.plan-journee').findMany({
            where: { agenda_semaine: agenda.id }
          });

          if (plans) {
            formattedAgenda.dayplans = [];
            for (let plan of plans) {
              // On va chercher les créneaux pour CHAQUE jour manuellement
              const slots = await strapi.db.query('api::creneau-horaire.creneau-horaire').findMany({
                where: { plan_journee: plan.id }
              });

              const formattedPlan = {
                ...plan,
                dayOfWeek: mapDayToEnglish(plan.jour_semaine),
                dayType: mapTypeToEnglish(plan.type_journee),
                time_slots: slots ? slots.map(slot => ({
                  ...slot,
                  startTime: slot.heure_debut,
                  endTime: slot.heure_fin,
                  isActive: slot.est_actif
                })) : []
              };
              formattedAgenda.dayplans.push(formattedPlan);
            }
          }
          doctor.weekagendas.push(formattedAgenda);
        }
        delete doctor.agendas_semaine;
      } else {
        console.warn(`DEBUG: getMyProfile - No agendas_semaine found or empty for doctor ${doctor.id}`);
      }
      ctx.send({ data: doctor });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async getDoctorAgenda(ctx) {
    try {
      const { id } = ctx.params;
      
      // On cherche d'abord le docteur pour avoir son ID numérique
      const doctor = await strapi.db.query('api::docteur.docteur').findOne({
        where: isNaN(id) ? { documentId: id } : { id: parseInt(id) }
      });

      if (!doctor) return ctx.notFound('Docteur introuvable');

      const agendas = await strapi.db.query('api::agenda-semaine.agenda-semaine').findMany({
        where: { docteur: doctor.id },
        orderBy: { id: 'desc' }
      });

      const formattedAgendas = [];
      for (const agenda of agendas) {
        const formattedAgenda = { 
          ...agenda,
          weekStartDate: agenda.date_debut_semaine 
        };
        const plans = await strapi.db.query('api::plan-journee.plan-journee').findMany({
          where: { agenda_semaine: agenda.id }
        });

        if (plans) {
          formattedAgenda.dayplans = [];
          for (const plan of plans) {
            const slots = await strapi.db.query('api::creneau-horaire.creneau-horaire').findMany({
              where: { plan_journee: plan.id }
            });

            formattedAgenda.dayplans.push({
              ...plan,
              dayOfWeek: mapDayToEnglish(plan.jour_semaine),
              dayType: mapTypeToEnglish(plan.type_journee),
              time_slots: slots ? slots.map(slot => ({
                ...slot,
                startTime: slot.heure_debut,
                endTime: slot.heure_fin,
                isActive: slot.est_actif
              })) : []
            });
          }
        }
        formattedAgendas.push(formattedAgenda);
      }

      ctx.send({ data: formattedAgendas });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async initializeAgenda(ctx) {
    try {
      const userId = ctx.state.user.id;
      const userDocId = ctx.state.user.documentId;
      console.log("DEBUG: Initializing agenda for user ID:", userId, "DocID:", userDocId);

      // Essayer de trouver le docteur par l'ID utilisateur
      let doctors = await strapi.entityService.findMany('api::docteur.docteur', {
        filters: { user: { id: userId } },
        limit: 1,
      });

      // Si non trouvé par ID, essayer par documentId
      if ((!doctors || doctors.length === 0) && userDocId) {
        console.log("DEBUG: Trying search by user documentId:", userDocId);
        doctors = await strapi.entityService.findMany('api::docteur.docteur', {
          filters: { user: { documentId: userDocId } },
          limit: 1,
        });
      }

      if (!doctors || doctors.length === 0) {
        console.log("DEBUG: Doctor profile still not found. Listing all doctors for debug...");
        const allDocs = await strapi.entityService.findMany('api::docteur.docteur', { populate: ['user'] });
        console.log("DEBUG: Total doctors in DB:", allDocs.length);
        allDocs.forEach(d => console.log(`Doctor ID: ${d.id}, User ID linked: ${d.user?.id || 'NULL'}`));
        
        return ctx.badRequest('Profil docteur introuvable pour cet utilisateur. Veuillez vérifier que votre profil est bien créé et lié à votre compte.');
      }
      
      const doctorId = doctors[0].id;
      const doctorDocId = doctors[0].documentId; // Strapi v5
      const weekStartDate = new Date().toISOString().substring(0, 10);
      console.log("DEBUG: Creating agenda for doctor ID:", doctorId, "DocID:", doctorDocId);
      
      let weekAgenda;
      try {
        weekAgenda = await strapi.documents('api::agenda-semaine.agenda-semaine').create({
          data: {
            date_debut_semaine: weekStartDate,
            statut: 'Publie',
            docteur: doctorDocId, // Format direct attendu par Strapi v5 Documents
          }
        });
        console.log("DEBUG: weekAgenda created successfully with DocID:", weekAgenda.documentId);
      } catch (err) {
        console.error("DEBUG: Failed to create weekAgenda:", err.message);
        throw err;
      }

      const frenchDays = ["Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"];

      for (let i = 0; i < 7; i++) {
        const date = new Date();
        date.setDate(date.getDate() + i);
        const formattedDate = date.toISOString().substring(0, 10);
        
        try {
          const plan = await strapi.documents('api::plan-journee.plan-journee').create({
            data: {
              jour_semaine: frenchDays[i],
              date: formattedDate,
              type_journee: 'normal',
              agenda_semaine: weekAgenda.documentId, // Format direct v5
            }
          });
          console.log(`DEBUG: Plan created for ${frenchDays[i]} (${plan.documentId})`);
        } catch (err) {
          console.error(`DEBUG: Failed to create plan for ${frenchDays[i]}:`, err.message);
        }
      }
      
      // On revérifie immédiatement si l'agenda a bien ses jours
      const verify = await strapi.documents('api::agenda-semaine.agenda-semaine').findOne({
        documentId: weekAgenda.documentId,
        populate: ['plans_journee']
      });
      console.log(`DEBUG: Verification - Agenda ${weekAgenda.documentId} has ${verify.plans_journee ? verify.plans_journee.length : 0} plans`);

      ctx.send({ message: "Agenda initialisé", success: true });
    } catch (err) {
      console.error("Erreur critique initializeAgenda:", err);
      ctx.badRequest(err.message || "Erreur interne lors de l'initialisation");
    }
  },

  async registerDoctor(ctx) {
    try {
      const bodyData = ctx.request.body.data || ctx.request.body;
      const result = await strapi.service('api::docteur.docteur').registerDoctor(bodyData);
      ctx.send({ message: "Succès", user: result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async updateDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const bodyData = ctx.request.body.data || ctx.request.body;
      const result = await strapi.service('api::docteur.docteur').updateDoctor(id, bodyData);
      ctx.send({ message: "Succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  },

  async deleteDoctorProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::docteur.docteur').deleteDoctor(id);
      ctx.send({ message: "Succès", result });
    } catch (err) {
      ctx.badRequest(err.message);
    }
  }
}));
