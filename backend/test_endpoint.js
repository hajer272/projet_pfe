const http = require('http');

const loginData = JSON.stringify({
  identifier: 'hajerpatient@gmail.com',
  password: 'Hajoura123!'
});

// Étape 1 : Connexion
const reqLogin = http.request({
  hostname: 'localhost',
  port: 1337,
  path: '/api/auth/local',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(loginData)
  }
}, (res) => {
  let body = '';
  res.on('data', (chunk) => body += chunk);
  res.on('end', () => {
    console.log("Statut login:", res.statusCode);
    if (res.statusCode !== 200) {
      console.error("Erreur login:", body);
      return;
    }
    
    const token = JSON.parse(body).jwt;
    console.log("JWT récupéré avec succès.");

    // Étape 2 : GET /api/rendez-vous/mes
    const reqMes = http.request({
      hostname: 'localhost',
      port: 1337,
      path: '/api/rendez-vous/mes',
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${token}`
      }
    }, (resMes) => {
      let bodyMes = '';
      resMes.on('data', (chunk) => bodyMes += chunk);
      resMes.on('end', () => {
        console.log("\nStatut /mes:", resMes.statusCode);
        try {
          console.log("Réponse /mes:", JSON.stringify(JSON.parse(bodyMes), null, 2));
        } catch (e) {
          console.log("Réponse brute /mes:", bodyMes);
        }
      });
    });
    
    reqMes.on('error', (err) => console.error("Erreur /mes:", err));
    reqMes.end();
  });
});

reqLogin.on('error', (err) => console.error("Erreur login request:", err));
reqLogin.write(loginData);
reqLogin.end();
