const http = require('http');

// Identifiants de test (Patient et Admin)
const PATIENT_CREDENTIALS = [
  { email: 'hajerpatient@gmail.com', password: 'Admin@1234' },
  { email: 'hajerpatient@gmail.com', password: 'Hajoura123!' }
];

const ADMIN_CREDENTIALS = [
  { email: 'hajeradmin@gmail.com', password: 'Admin@1234' },
  { email: 'admin@gmail.com', password: 'admin123' }
];

// Helper pour faire des requêtes HTTP simplifiées
function makeRequest(options, postData = null) {
  return new Promise((resolve, reject) => {
    const req = http.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => body += chunk);
      res.on('end', () => {
        resolve({
          statusCode: res.statusCode,
          headers: res.headers,
          body: body ? JSON.parse(body) : null
        });
      });
    });

    req.on('error', (err) => reject(err));

    if (postData) {
      req.write(JSON.stringify(postData));
    }
    req.end();
  });
}

// Fonction de login avec fallback sur plusieurs mots de passe
async function login(credentialsList) {
  for (const cred of credentialsList) {
    try {
      console.log(`Tentative de connexion pour : ${cred.email}...`);
      const response = await makeRequest({
        hostname: 'localhost',
        port: 1337,
        path: '/api/auth/local',
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
      }, {
        identifier: cred.email,
        password: cred.password
      });

      if (response.statusCode === 200 && response.body && response.body.jwt) {
        console.log(`✅ Connexion réussie pour : ${cred.email}`);
        return response.body.jwt;
      }
    } catch (e) {
      // Continuer à la tentative suivante
    }
  }
  throw new Error(`❌ Échec de la connexion pour tous les identifiants fournis.`);
}

async function runTests() {
  console.log("==========================================");
  console.log("🧪 DÉBUT DES TESTS DES NOUVEAUX ENDPOINTS");
  console.log("==========================================\n");

  try {
    // ----------------------------------------------------
    // TEST 1 : MISE A JOUR DU PROFIL PATIENT (PUT /api/auth/profile)
    // ----------------------------------------------------
    console.log("--- 👤 TEST 1 : MISE À JOUR PROFIL PATIENT ---");
    const patientToken = await login(PATIENT_CREDENTIALS);

    const updatePayload = {
      email: 'hajerpatient_new@gmail.com',
      username: 'Hajer Patient Modifie',
      address: 'Tunis Centre, Tunisie',
      phone: '+21655555555'
    };

    console.log("Envoi de la mise à jour du profil...");
    const updateResponse = await makeRequest({
      hostname: 'localhost',
      port: 1337,
      path: '/api/auth/profile',
      method: 'PUT',
      headers: {
        'Authorization': `Bearer ${patientToken}`,
        'Content-Type': 'application/json'
      }
    }, updatePayload);

    console.log("Statut HTTP :", updateResponse.statusCode);
    console.log("Réponse :", JSON.stringify(updateResponse.body, null, 2));
    if (updateResponse.statusCode === 200) {
      console.log("✅ TEST 1 RÉUSSI : Le profil a été mis à jour.\n");
    } else {
      console.log("❌ TEST 1 ÉCHOUÉ : Impossible de mettre à jour le profil.\n");
    }

    // ----------------------------------------------------
    // TEST 2 : RÉCUPÉRATION DES STATISTIQUES ADMINISTRATIVES (GET /api/administrateur/statistiques)
    // ----------------------------------------------------
    console.log("--- 📊 TEST 2 : STATISTIQUES ADMINISTRATIVES ---");
    const adminToken = await login(ADMIN_CREDENTIALS);

    console.log("Récupération des statistiques administratives...");
    const statsResponse = await makeRequest({
      hostname: 'localhost',
      port: 1337,
      path: '/api/administrateur/statistiques',
      method: 'GET',
      headers: {
        'Authorization': `Bearer ${adminToken}`
      }
    });

    console.log("Statut HTTP :", statsResponse.statusCode);
    console.log("Réponse :", JSON.stringify(statsResponse.body, null, 2));
    if (statsResponse.statusCode === 200) {
      console.log("✅ TEST 2 RÉUSSI : Les statistiques ont été récupérées avec succès.\n");
    } else {
      console.log("❌ TEST 2 ÉCHOUÉ : Impossible de récupérer les statistiques.\n");
    }

  } catch (err) {
    console.error("\n💥 Une erreur est survenue pendant les tests :", err.message);
  }

  console.log("==========================================");
  console.log("🏁 FIN DES TESTS");
  console.log("==========================================");
}

runTests();
