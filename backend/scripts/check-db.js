const mysql = require('mysql2/promise');

async function checkStructure() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'hajoura21022004',
    database: 'app_santé'
  });

  try {
    const [columns] = await connection.execute('SHOW COLUMNS FROM appointments');
    console.log('Colonnes trouvées dans la table appointments :');
    console.table(columns.map(c => c.Field));
  } catch (err) {
    console.error('Erreur :', err.message);
  } finally {
    await connection.end();
  }
}

checkStructure();
