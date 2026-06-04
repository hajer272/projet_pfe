const { DatabaseSync } = require('node:sqlite');
const path = require('path');

try {
  const dbPath = path.resolve(__dirname, '.tmp', 'data.db');
  console.log('Opening SQLite database at:', dbPath);
  
  const db = new DatabaseSync(dbPath);
  
  // List tables
  const tables = db.prepare("SELECT name FROM sqlite_master WHERE type='table'").all();
  console.log('--- TABLES ---');
  console.log(tables.map(t => t.name));

  // If up_users exists, query users
  try {
    const users = db.prepare("SELECT id, username, email, user_role FROM up_users").all();
    console.log('--- USERS ---');
    console.log(users);
  } catch (e) {
    console.log('Error reading up_users:', e.message);
  }

} catch (err) {
  console.error('Error:', err);
}
