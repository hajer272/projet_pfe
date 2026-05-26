'use strict';

const { createCoreController } = require('@strapi/strapi').factories;

module.exports = createCoreController('api::patient.patient', ({ strapi }) => ({
  async registerPatient(ctx) {
    try {
      const bodyData = ctx.request.body.data || ctx.request.body;
      const { username, email, password, adresse, telephone } = bodyData;
      const user = await strapi.service('api::patient.patient').registerPatient({ username, email, password, adresse, telephone });
      ctx.send({ message: "Patient créé avec succès", user });
    } catch (err) {
      console.error("Erreur register Patient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async updatePatientProfile(ctx) {
    try {
      const { id } = ctx.params;
      const bodyData = ctx.request.body.data || ctx.request.body; 
      const result = await strapi.service('api::patient.patient').updatePatient(id, bodyData);
      ctx.send({ message: "Patient mis à jour avec succès", result });
    } catch (err) {
      console.error("Erreur updatePatient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async deletePatientProfile(ctx) {
    try {
      const { id } = ctx.params;
      const result = await strapi.service('api::patient.patient').deletePatient(id);
      ctx.send({ message: "Patient supprimé avec succès", result });
    } catch (err) {
      console.error("Erreur supprimé Patient", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async me(ctx) {
    try {
      const user = ctx.state.user;
      if (!user) {
        ctx.status = 401;
        return ctx.body = { message: "Non authentifié" };
      }

      let patient = await strapi.db.query('api::patient.patient').findOne({
        where: {
          user: {
            $or: [
              { id: isNaN(user.id) ? undefined : parseInt(user.id) },
              { documentId: user.id }
            ]
          }
        },
        populate: ['dossier_medical']
      });

      if (!patient) {
        ctx.status = 404;
        return ctx.body = { message: "Profil patient introuvable" };
      }

      // Si le dossier médical n'existe pas, on le crée automatiquement
      if (!patient.dossier_medical) {
        console.log(`[Backend] Auto-création du dossier médical pour le patient ID ${patient.id}`);
        const record = await strapi.db.query('api::dossier-medical.dossier-medical').create({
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
        patient.dossier_medical = record;
      }

      return ctx.send({ data: [patient] }); // On renvoie une liste pour rester compatible avec le code frontend existant
    } catch (err) {
      console.error("Erreur patient.me", err.message);
      ctx.badRequest(err.message);
    }
  },
  
  async getAllPatients(ctx) {
    try {
      const userAuth = ctx.state.user;
      let patients = await strapi.service('api::patient.patient').getPatients();

      if (userAuth && userAuth.id) {
        // Chercher si c'est une réceptionniste
        const receptionist = await strapi.db.query('api::receptionniste.receptionniste').findOne({
          where: { user: userAuth.id },
          populate: ['categorie']
        });

        if (receptionist && receptionist.categorie) {
          console.log(`Filtrage des patients pour la réceptionniste de la catégorie: ${receptionist.categorie.nom}`);
          // On ne veut que les patients qui ont des RDV dans cette catégorie
          // Le filtrage post-récupération est nécessaire car getPatients renvoie un tableau aplati
          const rdvs = await strapi.entityService.findMany('api::rendez-vous.rendez-vous', {
            filters: { docteur: { categorie: { id: receptionist.categorie.id } } },
            populate: ['patient']
          });
          
          const validPatientIds = new Set(rdvs.map(r => r.patient?.id).filter(Boolean));
          patients = patients.filter(p => validPatientIds.has(p.profileId) || validPatientIds.has(p.id));
        }
      }

      ctx.send(patients);
    } catch (err) {
      console.error("Erreur getAllPatients", err.message);
      ctx.badRequest(err.message);
    }
  }
}));
