module.exports = async ({ strapi }) => {
  const allCategories = await strapi.db.query('api::categorie.categorie').findMany({});
  const allRecs = await strapi.db.query('api::receptionniste.receptionniste').findMany({});
  const allDocs = await strapi.db.query('api::docteur.docteur').findMany({});

  for (const rec of allRecs) {
    if (!rec.departement) continue;
    const dept = rec.departement.toLowerCase().trim();
    const matchedCat = allCategories.find(c => {
      const nom = (c.nom || '').toLowerCase().trim();
      return nom === dept || nom.includes(dept) || dept.includes(nom);
    });
    if (matchedCat) {
      const exists = await strapi.db.connection.raw(`SELECT id FROM receptionists_categorie_lnk WHERE receptionniste_id = ?`, [rec.id]);
      if (!exists[0].length) {
         await strapi.db.connection.raw(`INSERT INTO receptionists_categorie_lnk (receptionniste_id, categorie_id, receptionniste_ord) VALUES (?, ?, 1)`, [rec.id, matchedCat.id]);
      } else {
         await strapi.db.connection.raw(`UPDATE receptionists_categorie_lnk SET categorie_id = ? WHERE receptionniste_id = ?`, [matchedCat.id, rec.id]);
      }
    }
  }

  for (const doc of allDocs) {
    if (!doc.specialite) continue;
    const spec = doc.specialite.toLowerCase().trim();
    const matchedCat = allCategories.find(c => {
      const nom = (c.nom || '').toLowerCase().trim();
      return nom === spec || nom.includes(spec) || spec.includes(nom);
    });
    if (matchedCat) {
      const exists = await strapi.db.connection.raw(`SELECT id FROM doctors_categorie_lnk WHERE docteur_id = ?`, [doc.id]);
      if (!exists[0].length) {
         await strapi.db.connection.raw(`INSERT INTO doctors_categorie_lnk (docteur_id, categorie_id, docteur_ord) VALUES (?, ?, 1)`, [doc.id, matchedCat.id]);
      } else {
         await strapi.db.connection.raw(`UPDATE doctors_categorie_lnk SET categorie_id = ? WHERE docteur_id = ?`, [matchedCat.id, doc.id]);
      }
    }
  }

  console.log("Forced link table updates for all IDs (Draft & Published)!");
};
