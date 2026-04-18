'use strict';

const strapi = require('@strapi/strapi');

async function fixStatuses() {
  console.log('--- Démarrage de la migration des statuts ---');
  
  const instance = await strapi().load();
  
  try {
    // 1. Correction des rendez-vous avec statut 'published'
    const updatedPublished = await instance.db.query('api::appointment.appointment').updateMany({
      where: { status: 'Published' },
      data: { status: 'CONFIRMED' }
    });
    console.log(`${updatedPublished.count || 0} rendez-vous passés de "Published" à "CONFIRMED".`);

    // 2. Correction des rendez-vous avec statut 'confirmed' (minuscules)
    const updatedLowercase = await instance.db.query('api::appointment.appointment').updateMany({
      where: { status: 'confirmed' },
      data: { status: 'CONFIRMED' }
    });
    console.log(`${updatedLowercase.count || 0} rendez-vous passés de "confirmed" à "CONFIRMED".`);

    // 3. Correction des rendez-vous avec statut 'cancelled' (minuscules)
    const updatedCancelled = await instance.db.query('api::appointment.appointment').updateMany({
      where: { status: 'cancelled' },
      data: { status: 'CANCELLED' }
    });
    console.log(`${updatedCancelled.count || 0} rendez-vous passés de "cancelled" à "CANCELLED".`);

    console.log('--- Migration terminée avec succès ---');
  } catch (error) {
    console.error('Erreur lors de la migration:', error);
  } finally {
    process.exit(0);
  }
}

fixStatuses();
