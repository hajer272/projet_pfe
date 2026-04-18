const mysql = require('mysql2/promise');

async function initializeStatus() {
  const connection = await mysql.createConnection({
    host: 'localhost',
    user: 'root',
    password: 'hajoura21022004',
    database: 'app_santé'
  });

  try {
    console.log('--- Initialisation des statuts ---');
    const [rows] = await connection.execute("UPDATE appointments SET appointment_status = 'CONFIRMED' WHERE appointment_status IS NULL OR appointment_status = ''");
    console.log(`${rows.changedRows} rendez-vous ont été initialisés à CONFIRMED.`);
  } catch (err) {
    console.error('Erreur :', err.message);
  } finally {
    await connection.end();
  }
}

initializeStatus();
