const mysql = require('mysql2/promise');

async function migrate() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'hajoura21022004',
    database: 'app_santé'
  });

  try {
    console.log('--- Migration SQL Démarrée ---');
    
    // On ignore les erreurs si les colonnes n'existent pas encore (au cas où Strapi n'aurait pas encore redémarré)
    const [rows] = await connection.execute('UPDATE appointments SET appointment_status = UPPER(status) WHERE status IS NOT NULL');
    console.log(`${rows.changedRows} lignes mises à jour avec succès.`);
    
    console.log('--- Migration SQL Terminée ---');
  } catch (err) {
    console.error('Migration SQL échouée (l\'application Strapi doit peut-être redémarrer d\'abord pour créer la colonne) :', err.message);
  } finally {
    await connection.end();
  }
}

migrate();
