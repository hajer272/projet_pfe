module.exports = async ({ strapi }) => {
  // Step 1: Publish all draft receptionists using MySQL NOW()
  await strapi.db.connection.raw("UPDATE receptionists SET published_at = NOW() WHERE published_at IS NULL");
  console.log('Published all receptionists');

  // Step 2: Verify categories are visible on published entries
  const pub = await strapi.documents('api::receptionniste.receptionniste').findMany({ 
    status: 'published', 
    populate: ['categorie'] 
  });
  console.log('Published count:', pub.length);
  pub.forEach(r => console.log(`  ${r.departement} -> categorie: ${r.categorie?.nom || 'NULL'}`));

  // Step 3: If categories still null on published, re-insert links for published row IDs
  // Get all physical rows 
  const allRows = await strapi.db.connection.raw("SELECT id, department, published_at FROM receptionists ORDER BY id");
  console.log('\nAll DB rows:');
  allRows[0].forEach(r => console.log(`  id=${r.id}, dept=${r.department}, published=${r.published_at ? 'YES' : 'NO'}`));
};
