module.exports = async ({ strapi }) => {
  const allCategories = await strapi.db.query('api::categorie.categorie').findMany({});
  const profiles = await strapi.db.query('api::receptionniste.receptionniste').findMany({});
  
  for (const profile of profiles) {
    if (!profile.departement) continue;
    const dept = profile.departement.toLowerCase();
    const matchedCat = allCategories.find(c =>
      (c.nom || '').toLowerCase().includes(dept) ||
      dept.includes((c.nom || '').toLowerCase())
    );
    if (matchedCat) {
      console.log(`Setting category ${matchedCat.id} for profile ${profile.id}`);
      await strapi.db.query('api::receptionniste.receptionniste').update({
        where: { id: profile.id },
        data: { categorie: matchedCat.id }
      });
    }
  }
  console.log("Done linking categories.");
};
