
const strapi = require('@strapi/strapi');

async function checkData() {
  const instance = await strapi.createStrapi({ distDir: "./dist" }).load();
  
  const doctors = await instance.db.query('api::doctor.doctor').count();
  const patients = await instance.db.query('api::patient.patient').count();
  const categories = await instance.db.query('api::category.category').count();
  const receptionists = await instance.db.query('api::receptionist.receptionist').count();
  const users = await instance.db.query('plugin::users-permissions.user').findMany({ populate: ['role'] });

  console.log('--- Data Counts ---');
  console.log('Doctors:', doctors);
  console.log('Patients:', patients);
  console.log('Categories:', categories);
  console.log('Receptionists:', receptionists);
  console.log('Users:', users.length);
  
  users.forEach(u => {
    console.log(`User: ${u.username}, Role: ${u.user_role}, Email: ${u.email}`);
  });

  const recs = await instance.db.query('api::receptionist.receptionist').findMany({ populate: ['user', 'category'] });
  console.log('--- Receptionists Details ---');
  recs.forEach(r => {
    console.log(`Receptionist: ${r.user?.username}, Category: ${r.category?.name}, UserID: ${r.user?.id}`);
  });

  process.exit(0);
}

checkData().catch(err => {
  console.error(err);
  process.exit(1);
});
