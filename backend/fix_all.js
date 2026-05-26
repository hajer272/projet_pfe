module.exports = async ({ strapi }) => {
  const allCategories = await strapi.documents('api::categorie.categorie').findMany({ status: 'published' });
  const allDoctors = await strapi.documents('api::docteur.docteur').findMany({ status: 'published' });
  const allReceptionists = await strapi.documents('api::receptionniste.receptionniste').findMany({ status: 'published' });
  
  let docsFixed = 0;
  for (const doc of allDoctors) {
    if (!doc.specialite) continue;
    const spec = doc.specialite.toLowerCase().trim();
    const matchedCat = allCategories.find(c => {
      const nom = (c.nom || '').toLowerCase().trim();
      return nom === spec || nom.includes(spec) || spec.includes(nom);
    });
    if (matchedCat) {
      await strapi.documents('api::docteur.docteur').update({
        documentId: doc.documentId,
        data: { categorie: matchedCat.documentId }, // Strapi v5 document API uses documentId directly, but if not working try connect
        status: 'published'
      });
      docsFixed++;
      console.log(`Fixed doctor ${doc.documentId} -> category ${matchedCat.documentId}`);
    }
  }

  let recFixed = 0;
  for (const rec of allReceptionists) {
    if (!rec.departement) continue;
    const dept = rec.departement.toLowerCase().trim();
    const matchedCat = allCategories.find(c => {
      const nom = (c.nom || '').toLowerCase().trim();
      return nom === dept || nom.includes(dept) || dept.includes(nom);
    });
    if (matchedCat) {
      await strapi.documents('api::receptionniste.receptionniste').update({
        documentId: rec.documentId,
        data: { categorie: matchedCat.documentId }, // Wait, actually entityService uses connect. Documents might just need the string. If it didn't work, we'll fallback to entityService
        status: 'published'
      });
      recFixed++;
      console.log(`Fixed receptionist ${rec.documentId} -> category ${matchedCat.documentId}`);
    }
  }
  
  // FALLBACK: Use DB QUERY
  for (const doc of allDoctors) {
      if (!doc.specialite) continue;
      const spec = doc.specialite.toLowerCase().trim();
      const matchedCat = allCategories.find(c => {
        const nom = (c.nom || '').toLowerCase().trim();
        return nom === spec || nom.includes(spec) || spec.includes(nom);
      });
      if (matchedCat) {
        // entityService is the most robust way to update relations
        await strapi.entityService.update('api::docteur.docteur', doc.id, {
            data: { categorie: matchedCat.id } // Connect the relation
        });
      }
  }
  for (const rec of allReceptionists) {
      if (!rec.departement) continue;
      const dept = rec.departement.toLowerCase().trim();
      const matchedCat = allCategories.find(c => {
        const nom = (c.nom || '').toLowerCase().trim();
        return nom === dept || nom.includes(dept) || dept.includes(nom);
      });
      if (matchedCat) {
        await strapi.entityService.update('api::receptionniste.receptionniste', rec.id, {
            data: { categorie: matchedCat.id }
        });
      }
  }

  console.log(`Docs fixed: ${docsFixed}, Receptionists fixed: ${recFixed}`);
};
