const Database = require('better-sqlite3');
const path = require('path');

try {
  const dbPath = path.join(__dirname, '.tmp', 'data.db');
  console.log('Opening database at:', dbPath);
  const db = new Database(dbPath, { readonly: true });
  
  // List all users
  const stmt = db.prepare('SELECT id, username, email, user_role FROM up_users LIMIT 50');
  const users = stmt.all();
  console.log('--- USERS ---');
  console.log(users);

  // List all doctors
  const stmtDoc = db.prepare('SELECT id, nom, user_id FROM docteurs LIMIT 50');
  const doctors = stmtDoc.all();
  console.log('--- DOCTORS ---');
  console.log(doctors);

  // List medical records
  const stmtMed = db.prepare('SELECT id, patient_id FROM dossier_medicals LIMIT 50');
  const records = stmtMed.all();
  console.log('--- MEDICAL RECORDS ---');
  console.log(records);

} catch (err) {
  console.error('Error querying SQLite:', err);
}
