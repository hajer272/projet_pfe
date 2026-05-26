const strapi = require('@strapi/strapi');

async function run() {
  const instance = await strapi.createStrapi().load();
  try {
    const user = await instance.db.query("plugin::users-permissions.user").findOne({
      where: { email: "hajerpatient@gmail.com" },
      populate: ['patient']
    });
    
    if (!user) {
      console.log("User hajerpatient@gmail.com not found!");
      return;
    }
    
    console.log("User Details:");
    console.log(`ID: ${user.id}, Username: ${user.username}, Email: ${user.email}`);
    
    let patientId = user.patient?.id;
    if (!patientId) {
      const p = await instance.db.query("api::patient.patient").findOne({
        where: { user: user.id }
      });
      patientId = p?.id;
    }
    
    console.log(`Patient Profile ID: ${patientId}`);
    
    if (patientId) {
      const rdvs = await instance.db.query('api::rendez-vous.rendez-vous').findMany({
        where: { patient: patientId },
        populate: ['patient', 'docteur']
      });
      console.log(`Appointments count for this patient: ${rdvs.length}`);
      rdvs.forEach(r => {
        console.log(`Appointment ID: ${r.id}, Date: ${r.date_rendez_vous}, Status: ${r.statut_rendez_vous}`);
      });
    } else {
      console.log("No patient profile found for this user!");
    }
  } catch (err) {
    console.error(err);
  } finally {
    process.exit(0);
  }
}

run();
