const admin = require('firebase-admin');

let firebaseApp = null;

function getFirebaseApp() {
  if (firebaseApp) return firebaseApp;
  firebaseApp = admin.initializeApp({
    credential: admin.credential.cert({
      projectId: process.env.project_id,
      clientEmail: process.env.client_email,
      privateKey: process.env.private_key?.replace(/\\n/g, '\n'),
    }),
  });
  return firebaseApp;
}

function getFirestore() {
  return getFirebaseApp().firestore();
}


async function createConsultation({ rendezvousId, patientId, doctorId, patientName, doctorName, patientUid, doctorUid, type }) {
  const db = getFirestore();
  const ref = db.collection('consultation').doc(String(rendezvousId));
  const snap = await ref.get();

  if (snap.exists) {
    console.log(`Consultation ${rendezvousId} déjà existante dans Firebase`);
    return ref;
  }

  await ref.set({
    appointmentId: String(rendezvousId),
    emetteur: String(patientId),
    recepteur: String(doctorId),
    patientName: patientName || 'Patient',
    doctorName: doctorName || 'Docteur',
    patientUid: patientUid || null,
    doctorUid: doctorUid || null,
    type: type || 'normal',
    status: 'active',
    lastMessage: 'La consultation a commencé.',
    lastMessageTime: admin.firestore.FieldValue.serverTimestamp(),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return ref;
}

async function sendPushNotification(token, title, body, data = {}) {
  if (!token) return;
  const messaging = getFirebaseApp().messaging();
  
  const message = {
    notification: { title, body },
    data: data,
    token: token,
  };

  try {
    const response = await messaging.send(message);
    console.log('Successfully sent message:', response);
    return response;
  } catch (error) {
    console.error('Error sending message:', error);
  }
}

module.exports = {
  createConsultation,
  sendPushNotification,
  getFirestore,
};