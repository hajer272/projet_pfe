const strapi = require('@strapi/strapi');

async function checkDoctorUser() {
  const app = await strapi().load();
  const doctors = await app.entityService.findMany('api::docteur.docteur', {
    populate: ['user'],
  });
  console.log(`Total doctors: ${doctors.length}`);
  doctors.forEach(d => {
    console.log(`Doctor ID: ${d.id}, User ID: ${d.user?.id}, User Email: ${d.user?.email}`);
  });
  process.exit(0);
}

checkDoctorUser();
