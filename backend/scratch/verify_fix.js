
const strapi = require('@strapi/strapi');

async function testDelete() {
  const instance = await strapi.createStrapi({ distDir: "./dist" }).load();
  
  console.log("--- Testing Patient Deletion Logic ---");
  
  // 1. Créer un patient de test
  const role = await instance.db.query("plugin::users-permissions.role").findOne({ where: { type: "authenticated" } });
  const user = await instance.plugins['users-permissions'].services.user.add({
    username: "test_delete_user",
    email: "test_delete@example.com",
    password: "password123",
    role: role.id,
    user_role: "patient"
  });
  
  const profile = await instance.entityService.create("api::patient.patient", {
    data: {
      nom: "Test Delete",
      user: user.id,
      publishedAt: new Date()
    }
  });
  
  console.log(`Created test user ID: ${user.id}, DocumentID: ${user.documentId}`);
  console.log(`Created test profile ID: ${profile.id}, DocumentID: ${profile.documentId}`);
  
  try {
    // Test 1: Supprimer via User Numeric ID
    console.log("\nTesting deletion via User ID...");
    const result1 = await instance.service('api::patient.patient').deletePatient(user.id);
    console.log("Result 1:", result1);
  } catch (e) {
    console.error("Test 1 failed:", e.message);
  }
  
  // Re-créer pour Test 2
  const user2 = await instance.plugins['users-permissions'].services.user.add({
    username: "test_delete_user_2",
    email: "test_delete_2@example.com",
    password: "password123",
    role: role.id,
    user_role: "patient"
  });
  const profile2 = await instance.entityService.create("api::patient.patient", {
    data: { nom: "Test Delete 2", user: user2.id, publishedAt: new Date() }
  });
  
  try {
    // Test 2: Supprimer via Profile Document ID
    console.log("\nTesting deletion via Profile Document ID...");
    const result2 = await instance.service('api::patient.patient').deletePatient(profile2.documentId);
    console.log("Result 2:", result2);
  } catch (e) {
    console.error("Test 2 failed:", e.message);
  }

  process.exit(0);
}

testDelete().catch(err => {
  console.error(err);
  process.exit(1);
});
