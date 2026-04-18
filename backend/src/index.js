'use strict';// Le fichier index.js dans le dossier src est utilisé pour exécuter du code au démarrage de l'application Strapi.
//  C'est un bon endroit pour créer un utilisateur admin par défaut si aucun n'existe déjà.

module.exports = {
  register(/*{ strapi }*/) {},// Cette fonction est appelée lors de l'inscription d'un utilisateur, mais nous n'en avons pas besoin pour notre cas d'utilisation spécifique, donc elle est laissée vide.

  async bootstrap({ strapi }) {
    // Enregistrement global du cycle de vie pour les rendez-vous
    strapi.db.lifecycles.subscribe({
      models: ['api::appointment.appointment'],
      async afterCreate(event) {
        const { result } = event;
        if (result.appointmentStatus === 'CONFIRMED') {
          console.log("🚀 [GLOBAL] Synchronisation Firebase déclenchée !");
          const firebaseService = require('./firebase/firebase.service');
          
          const appointment = await strapi.db.query('api::appointment.appointment').findOne({
            where: { id: result.id },
            populate: ['patient', 'doctor']
          });

          if (appointment && appointment.patient && appointment.doctor) {
            try {
              await firebaseService.createConsultation({
                rendezvousId: appointment.id,
                patientId: appointment.patient.id,
                doctorId: appointment.doctor.id,
                patientName: appointment.patient.nom || appointment.patient.username,
                type: appointment.type
              });
              await firebaseService.createConversation({
                rendezvousId: appointment.id,
                patientUid: appointment.patient.firebaseUid || `user_${appointment.patient.id}`,
                doctorUid: appointment.doctor.firebaseUid || `doctor_${appointment.doctor.id}`,
                patientId: appointment.patient.id,
                doctorId: appointment.doctor.id,
              });
              console.log("✅ [GLOBAL] Firebase Sync OK");
            } catch (e) {
              console.error("❌ [GLOBAL] Firebase Sync Error:", e.message);
            }
          }
        }
      },
      async afterUpdate(event) {
        const { result } = event;
        if (result.appointmentStatus === 'CONFIRMED') {
          // On évite les doublons en vérifiant si la consultation existe déjà via le service
          const firebaseService = require('./firebase/firebase.service');
          const appointment = await strapi.db.query('api::appointment.appointment').findOne({
            where: { id: result.id },
            populate: ['patient', 'doctor']
          });
          if (appointment && appointment.patient && appointment.doctor) {
             try {
                await firebaseService.createConsultation({
                  rendezvousId: appointment.id,
                  patientId: appointment.patient.id,
                  doctorId: appointment.doctor.id,
                  patientName: appointment.patient.nom || appointment.patient.username,
                  type: appointment.type
                });
                await firebaseService.createConversation({
                  rendezvousId: appointment.id,
                  patientUid: appointment.patient.firebaseUid || `user_${appointment.patient.id}`,
                  doctorUid: appointment.doctor.firebaseUid || `doctor_${appointment.doctor.id}`,
                  patientId: appointment.patient.id,
                  doctorId: appointment.doctor.id,
                });
             } catch (e) {}
          }
        }
      }
    });

    try {
      // 1. On vérifie si l'utilisateur existe déjà
      const exist = await strapi.db.query('plugin::users-permissions.user').findOne({ // plugin::users-permissions.user est la table des utilisateurs gérée par le plugin users-permissions de Strapi
        where: { email: "admin@gmail.com" } 
      });

      if (!exist) {
        // 2. On récupère le rôle désiré
        const role = await strapi.db.query('plugin::users-permissions.role').findOne({//query pour récupérer le rôle "authenticated" qui est le rôle par défaut pour les utilisateurs qui peuvent se connecter
          where: { type: "authenticated" } // authenticated est le rôle par défaut pour les utilisateurs qui peuvent se connecter, vous pouvez choisir un autre rôle si vous en avez créé un personnalisé
        });

        if (!role) {
          console.error("Erreur: Le rôle 'authenticated' n'a pas été trouvé.");
          return;
        }

        // 3. Création de l'utilisateur avec la bonne méthode Strapi 
        await strapi.entityService.create('plugin::users-permissions.user', {//entityService.create est la méthode recommandée pour créer des entrées dans la base de données avec Strapi, elle gère automatiquement les relations et les validations
          data: {
            username: "admin",
            email: "admin@gmail.com",
            password: "admin123",
            role: role.id,
            confirmed: true,        // Requis pour pouvoir se connecter
            provider: "local",      // Requis par défaut
            user_role: "admin", // Champ personnalisé pour différencier les rôles d'utilisateur, ici "admin" pour l'administrateur
          }
        });

        console.log(" Admin user created successfully!");
      } else {
        // 4. L'utilisateur existe déjà
        console.log("admin@gmail.com existe déjà dans la base de données.");
      }
      
    } catch (error) {
      // 5. On affiche l'erreur si quelque chose casse
      console.error("Erreur lors de la création de l'admin:", error.message);
    }
  }
};
