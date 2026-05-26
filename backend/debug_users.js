
const strapi = require('@strapi/strapi');

async function debugUsers() {
  const app = await strapi().load();
  
  const users = await app.db.query('plugin::users-permissions.user').findMany({
    limit: 10,
    populate: ['role']
  });

  console.log('--- Users Debug ---');
  users.forEach(u => {
    console.log(`ID: ${u.id}, Username: ${u.username}, RoleField: ${u.user_role}, StrapiRole: ${u.role?.name}`);
  });

  process.exit(0);
}

debugUsers().catch(err => {
  console.error(err);
  process.exit(1);
});
