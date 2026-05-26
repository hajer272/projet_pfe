
const strapi = require('@strapi/strapi');

async function checkDoctors() {
  const app = await strapi().load();
  const doctors = await app.entityService.findMany('api::docteur.docteur', {
    populate: ['user']
  });
  console.log('--- DOCTORS ---');
  console.log(JSON.stringify(doctors.map(d => ({
    id: d.id,
    documentId: d.documentId,
    nom: d.nom,
    userId: d.user?.id,
    username: d.user?.username
  })), null, 2));
  process.exit(0);
}

checkDoctors().catch(err => {
  console.error(err);
  process.exit(1);
});
