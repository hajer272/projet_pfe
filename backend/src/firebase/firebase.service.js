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

/**
 * Crée une consultation dans Firestore
 */
async function createConsultation({ rendezvousId, patientId, doctorId, patientName, type }) {
  const db = getFirestore();
  const ref = db.collection('consultations').doc(String(rendezvousId));
  const snap = await ref.get();

  if (snap.exists) {
    console.log(`Consultation ${rendezvousId} déjà existante`);
    return ref;
  }

  await ref.set({
    rendezvousId: String(rendezvousId),
    patientId: String(patientId),
    doctorId: String(doctorId),
    patientName: patientName || 'Patient',
    type: type || 'normal',
    status: 'Upcoming',
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return ref;
}

/**
 * Crée une conversation (Chat) dans Firestore
 */
async function createConversation({
  rendezvousId,
  patientUid,
  doctorUid,
  patientId,
  doctorId
}) {
  const db = getFirestore();
  const ref = db.collection('conversations').doc(String(rendezvousId));
  const snap = await ref.get();

  if (snap.exists) {
    console.log(`Conversation ${rendezvousId} déjà existante`);
    return ref;
  }

  await ref.set({
    rendezvousId: String(rendezvousId),
    participants: [patientUid, doctorUid],
    participantIds: {
      patient: String(patientId),
      doctor: String(doctorId),
    },
    lastMessage: null,
    lastMessageAt: null,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return ref;
}

async function notifyConversationCreated() {
  console.log("Notification Firebase");
}

module.exports = {
  createConsultation,
  createConversation,
  notifyConversationCreated,
  getFirestore,
};