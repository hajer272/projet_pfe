const strapi = require('@strapi/strapi');

async function checkAgendas() {
  const app = await strapi().load();
  const agendas = await app.entityService.findMany('api::agenda-semaine.agenda-semaine', {
    populate: ['docteur'],
  });
  console.log(`Total agendas: ${agendas.length}`);
  agendas.forEach(a => {
    console.log(`Agenda ID: ${a.id}, Doctor ID: ${a.docteur?.id}, Start Date: ${a.date_debut_semaine}`);
  });
  process.exit(0);
}

checkAgendas();
