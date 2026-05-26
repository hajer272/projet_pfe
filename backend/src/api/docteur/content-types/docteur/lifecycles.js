module.exports = {
  async beforeDelete(event) {
    const { params } = event;
    
    // Récupérer le docteur avec son utilisateur associé avant la suppression
    const doctor = await strapi.db.query('api::docteur.docteur').findOne({
      where: params.where,
      populate: ['user'],
    });

    if (doctor && doctor.user) {
      // Sauvegarder l'ID de l'utilisateur dans l'état de l'événement
      event.state.userIdToDelete = doctor.user.id;
    }
  },

  async afterDelete(event) {
    const { userIdToDelete } = event.state;

    // Si on a trouvé un utilisateur associé, on le supprime
    if (userIdToDelete) {
      console.log(`[Lifecycle] Suppression de l'utilisateur ${userIdToDelete} associé au docteur supprimé.`);
      try {
        await strapi.db.query('plugin::users-permissions.user').delete({
          where: { id: userIdToDelete },
        });
      } catch (err) {
        console.error("[Lifecycle] Erreur lors de la suppression de l'utilisateur :", err);
      }
    }
  },

  async beforeDeleteMany(event) {
    const { params } = event;
    
    // Récupérer tous les docteurs concernés par la suppression multiple
    const doctors = await strapi.db.query('api::docteur.docteur').findMany({
      where: params.where,
      populate: ['user'],
    });

    // Sauvegarder les IDs des utilisateurs
    event.state.userIdsToDelete = doctors
      .filter(doc => doc.user)
      .map(doc => doc.user.id);
  },

  async afterDeleteMany(event) {
    const { userIdsToDelete } = event.state;

    // Supprimer tous les utilisateurs associés
    if (userIdsToDelete && userIdsToDelete.length > 0) {
      console.log(`[Lifecycle] Suppression multiple des utilisateurs : ${userIdsToDelete.join(', ')}`);
      try {
        await strapi.db.query('plugin::users-permissions.user').deleteMany({
          where: { id: { $in: userIdsToDelete } },
        });
      } catch (err) {
        console.error("[Lifecycle] Erreur lors de la suppression multiple des utilisateurs :", err);
      }
    }
  }
};
