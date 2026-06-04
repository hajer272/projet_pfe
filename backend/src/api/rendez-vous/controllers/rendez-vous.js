const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::rendez-vous.rendez-vous', ({ strapi }) => ({
  async find(ctx) {
    const userAuth = ctx.state.user;
    let filters = {};

    try {
      // Si c'est une réceptionniste, on filtre par sa catégorie
      const receptionniste = await strapi.db.query('api::receptionniste.receptionniste').findOne({
        where: { user: userAuth.id },
        populate: ['categorie']
      });

      if (receptionniste && receptionniste.categorie) {
        console.log(`Filtrage des rendez-vous pour la catégorie: ${receptionniste.categorie.nom} (ID: ${receptionniste.categorie.id})`);
        filters = {
          $or: [
            { docteur: { categorie: { id: receptionniste.categorie.id } } },
            { docteur_demande: { categorie: { id: receptionniste.categorie.id } } }
          ]
        };
      }

      const appointments = await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
        sort: { date_rendez_vous: 'desc' },
        filters,
        populate: {
          patient: {
            populate: ['user']
          },
          docteur: {
            populate: ['user', 'categorie']
          },
          docteur_demande: {
            populate: ['user', 'categorie']
          },
          docteur_assigne: {
            populate: ['user', 'categorie']
          },
          creneau_horaire: {
            populate: '*'
          },
        }
      });

      console.log(`DEBUG: Rendez-vous trouvés pour cette catégorie: ${appointments.length}`);

      const formatted = await Promise.all(appointments.map(async (app) => {
        const patient = app.patient;
        let docteur = app.docteur || app.docteur_demande || app.docteur_assigne;

        // Fallback pour le docteur via le créneau horaire
        if (!docteur && app.creneau_horaire) {
          const slotId = app.creneau_horaire.id;
          console.log(`DEBUG: Recherche directe du docteur pour le créneau ID: ${slotId}`);
          
          try {
            const potentialDoctors = await strapi.entityService.findMany('api::docteur.docteur', {
              filters: {
                agendas_semaine: {
                  plans_journee: {
                    creneaux_horaires: {
                      id: slotId
                    }
                  }
                }
              },
              populate: ['user', 'categorie']
            });

            if (potentialDoctors && potentialDoctors.length > 0) {
              docteur = potentialDoctors[0];
              console.log(`DEBUG: Docteur trouvé par filtre: ${docteur.nom || docteur.user?.username}`);
            } else {
              console.log(`DEBUG: Aucun docteur trouvé pour le créneau ${slotId}`);
            }
          } catch (err) {
            console.error(`DEBUG: Erreur recherche docteur pour créneau ${slotId}:`, err.message);
          }
        }

        // DEUXIÈME FALLBACK: Recherche inversée (Si le docteur possède ce RDV dans sa liste)
        if (!docteur) {
          console.log(`DEBUG: Recherche inversée pour le RDV ID: ${app.id}`);
          try {
            const doctorsWithThisAppt = await strapi.entityService.findMany('api::docteur.docteur', {
              filters: {
                rendez_vous: { id: app.id }
              },
              populate: ['user', 'categorie']
            });
            if (doctorsWithThisAppt && doctorsWithThisAppt.length > 0) {
              docteur = doctorsWithThisAppt[0];
              console.log(`DEBUG: Docteur trouvé par relation inversée: ${docteur.nom || docteur.user?.username}`);
            }
          } catch (err) {
            console.error(`DEBUG: Erreur recherche inversée pour RDV ${app.id}:`, err.message);
          }
        }

        const patientName = patient?.nom || patient?.user?.username || 'N/A';
        const docteurName = docteur?.nom || docteur?.user?.username || 'Docteur';

        return {
          id: app.id,
          statut_rendez_vous: app.statut_rendez_vous,
          date_rendez_vous: app.date_rendez_vous,
          createdAt: app.createdAt,
          type: app.type,
          ordonnance: app.ordonnance,
          arrivee_patient: app.arrivee_patient,
          patient: patient ? { id: patient.id, nom: patientName, telephone: patient.telephone } : null,
          docteur: docteur ? { id: docteur.id, nom: docteurName, specialite: docteur.specialite || docteur.categorie?.nom } : null,
          creneau_horaire: app.creneau_horaire ? { id: app.creneau_horaire.id, startTime: app.creneau_horaire.startTime } : null,
          statut_paiement: app.statut_paiement,
        };
      }));

      ctx.send({ data: formatted });
    } catch (err) {
      console.error('ERROR find appointments:', err);
      ctx.throw(400, err.message);
    }
  },

  async create(ctx) {
    const { timeSlotId, docteurId, type, notes } = ctx.request.body.data;
    const userAuthId = ctx.state.user.id;

    try {
      const appointment = await strapi.service('api::rendez-vous.rendez-vous').createAppointment({
        userAuthId,
        timeSlotId,
        docteurId,
        type,
        notes
      });
      ctx.send({ data: appointment });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async update(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;
    const data = ctx.request.body.data;

    try {
      const updated = await strapi.service('api::rendez-vous.rendez-vous').updateAppointment(appointmentId, userAuthId, data);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async cancel(ctx) {
    const appointmentId = ctx.params.id;
    const userAuthId = ctx.state.user.id;

    try {
      const updated = await strapi.service('api::rendez-vous.rendez-vous').cancelAppointment(appointmentId, userAuthId);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async myAppointments(ctx) {
    const userAuthId = ctx.state.user.id;

    try {
      const appointments = await strapi.service('api::rendez-vous.rendez-vous').myAppointments(userAuthId);
      
      // Enrichissement manuel sécurisé
      const enriched = await Promise.all(appointments.map(async (app) => {
        const d = app.docteur || app.docteur_demande || app.docteur_assigne;
        const doctorId = d?.id;
        
        let doctorName = 'Médecin';
        let specialite = 'Médecine Générale';
        let fullDoctorInfo = d;

        if (!doctorId) {
          // SUPER FALLBACK: Si pas de docteur direct, on cherche via le créneau horaire
          if (app.creneau_horaire?.id) {
            try {
              const fullSlot = await strapi.db.query('api::creneau-horaire.creneau-horaire').findOne({
                where: { id: app.creneau_horaire.id },
                populate: {
                  plan_journee: {
                    populate: {
                      agenda_semaine: {
                        populate: ['docteur']
                      }
                    }
                  }
                }
              });
              const recoveredDoctor = fullSlot?.plan_journee?.agenda_semaine?.docteur;
              if (recoveredDoctor) {
                const fullDoctor = await strapi.db.query('api::docteur.docteur').findOne({
                  where: { id: recoveredDoctor.id },
                  populate: ['user', 'categorie']
                });
                if (fullDoctor) {
                  fullDoctorInfo = fullDoctor;
                  doctorName = fullDoctor.nom || fullDoctor.user?.username || 'Docteur';
                  specialite = fullDoctor.specialite || (fullDoctor.categorie ? fullDoctor.categorie.nom : 'Médecine Générale');
                }
              }
            } catch (e) {
              console.error("Erreur super-fallback docteur:", e);
            }
          }
        } else {
          try {
            const fullDoctor = await strapi.db.query('api::docteur.docteur').findOne({
              where: { id: doctorId },
              populate: ['user', 'categorie']
            });

            if (fullDoctor) {
              fullDoctorInfo = fullDoctor;
              doctorName = fullDoctor.nom || fullDoctor.user?.username || 'Docteur';
              specialite = fullDoctor.specialite || 
                           (fullDoctor.categorie ? fullDoctor.categorie.nom : 'Médecine Générale');
            }
          } catch (e) {
            console.error("Erreur enrichissement docteur:", e);
          }
        }

        return {
          ...app,
          doctorName,
          specialite,
          docteur: app.docteur || fullDoctorInfo,
          docteur_demande: app.docteur_demande || fullDoctorInfo,
          docteur_assigne: app.docteur_assigne || fullDoctorInfo
        };
      }));

      ctx.send({ data: enriched });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async doctorAppointments(ctx) {
    const userAuthId = ctx.state.user.id;

    try {
      const appointments = await strapi.service('api::rendez-vous.rendez-vous').doctorAppointments(userAuthId);
      ctx.send({ data: appointments });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async confirm(ctx) {
    const appointmentId = ctx.params.id;
    try {
      const updated = await strapi.service('api::rendez-vous.rendez-vous').confirmAppointment(appointmentId);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async activate(ctx) {
    const appointmentId = ctx.params.id;
    try {
      const activated = await strapi.service('api::rendez-vous.rendez-vous').activateAppointment(appointmentId);
      ctx.send({ data: activated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async complete(ctx) {
    const { id } = ctx.params;
    try {
      const updated = await strapi.service('api::rendez-vous.rendez-vous').completeAppointment(id);
      ctx.send({ data: updated });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },

  async getPatientRecord(ctx) {
    const { id } = ctx.params;
    try {
      // Trouver d'abord le patient par son id (entier) ou documentId (string)
      const patient = await strapi.db.query('api::patient.patient').findOne({
        where: {
          $or: [
            { id: isNaN(id) ? -1 : parseInt(id) },
            { documentId: id }
          ]
        }
      });

      if (!patient) {
        ctx.status = 404;
        return ctx.body = { message: "Patient introuvable" };
      }

      let record = await strapi.db.query('api::dossier-medical.dossier-medical').findOne({
        where: { patient: patient.id }
      });

      if (!record) {
        record = await strapi.db.query('api::dossier-medical.dossier-medical').create({
          data: { 
            patient: patient.id, 
            publishedAt: new Date(),
            historique: "",
            allergies: "",
            ordonnance: "",
            analyses: "",
            radios: "",
            medicaments: ""
          }
        });
      }
      ctx.send({ data: record });
    } catch (err) {
      console.error("Error in getPatientRecord:", err.message);
      ctx.throw(400, err.message);
    }
  },

  async updatePatientRecord(ctx) {
    const { id } = ctx.params;
    const { data } = ctx.request.body;
    try {
      // Trouver d'abord le patient par son id (entier) ou documentId (string)
      const patient = await strapi.db.query('api::patient.patient').findOne({
        where: {
          $or: [
            { id: isNaN(id) ? -1 : parseInt(id) },
            { documentId: id }
          ]
        }
      });

      if (!patient) {
        ctx.status = 404;
        return ctx.body = { message: "Patient introuvable" };
      }

      // Trouver le dossier médical associé à ce patient (via son ID entier)
      let record = await strapi.db.query('api::dossier-medical.dossier-medical').findOne({
        where: { patient: patient.id }
      });

      if (!record) {
        // Si le dossier n'existe pas encore, on le crée automatiquement avec tous les champs
        record = await strapi.db.query('api::dossier-medical.dossier-medical').create({
          data: { 
            patient: patient.id, 
            publishedAt: new Date(),
            historique: data.historique || "",
            allergies: data.allergies || "",
            ordonnance: data.ordonnance || "",
            analyses: data.analyses || "",
            radios: data.radios || "",
            medicaments: data.medicaments || ""
          }
        });
      } else {
        // Sinon, on le met à jour
        record = await strapi.db.query('api::dossier-medical.dossier-medical').update({
          where: { id: record.id },
          data: data
        });
      }

      ctx.send({ data: record });
    } catch (err) {
      console.error("Error updating patient record:", err.message);
      ctx.throw(400, err.message);
    }
  },

  async deleteAppointment(ctx) {
    const { id } = ctx.params;
    try {
      await strapi.db.query('api::rendez-vous.rendez-vous').delete({
        where: { id: id }
      });
      ctx.send({ message: "Rendez-vous supprimé" });
    } catch (err) {
      ctx.throw(400, err.message);
    }
  },
}));
