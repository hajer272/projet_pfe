
const strapi = require('@strapi/strapi');

async function debug() {
  const app = await strapi().load();
  
  console.log("--- DEBUG USERS & PATIENTS ---");
  
  const users = await app.db.query('plugin::users-permissions.user').findMany({
    populate: ['patient']
  });
  
  console.log(`Total Users: ${users.length}`);
  users.forEach(u => {
    console.log(`User: ${u.username} (ID: ${u.id}, DocID: ${u.documentId}, Role: ${u.user_role})`);
    console.log(`  Linked Patient: ${u.patient ? 'YES (ID: ' + u.patient.id + ')' : 'NO'}`);
  });

  const patients = await app.db.query('api::patient.patient').findMany({
    populate: ['user']
  });
  
  console.log(`\nTotal Patients: ${patients.length}`);
  patients.forEach(p => {
    console.log(`Patient: ${p.nom} (ID: ${p.id}, DocID: ${p.documentId})`);
    console.log(`  Linked User: ${p.user ? 'YES (ID: ' + p.user.id + ')' : 'NO'}`);
  });

  process.exit(0);
}

debug();
