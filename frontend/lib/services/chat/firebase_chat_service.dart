import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseChatService {
  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      return null;
    }
  }

  /// Récupère le flux de messages en temps réel
  Stream<QuerySnapshot> getMessages(String conversationId) {
    final fs = _firestore;
    if (fs == null) {
      return Stream.error("Firebase non initialisé. Vérifiez votre configuration.");
    }
    return fs
        .collection('conversations')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Crée ou récupère une conversation liée à un rendez-vous.
  Future<String> createOrGetConversation({
    required String appointmentId,
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    String? patientUid,
    String? doctorUid,
  }) async {
    final fs = _firestore;
    if (fs == null) return "";
    
    final docRef = fs.collection('conversations').doc(appointmentId);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'appointmentId': appointmentId,
        'patientId': patientId,
        'doctorId': doctorId,
        'patientName': patientName,
        'doctorName': doctorName,
        'patientUid': patientUid,
        'doctorUid': doctorUid,
        'createdAt': FieldValue.serverTimestamp(),
        'lastMessage': 'La consultation a commencé.',
        'lastMessageTime': FieldValue.serverTimestamp(),
        'status': 'active'
      });
    }
    return docRef.id;
  }
  
  Future<void> sendMessage({
    required String conversationId, 
    required String senderId, 
    required String text
  }) async {
    final fs = _firestore;
    if (fs == null) return;

    final batch = fs.batch();
    final messageRef = fs.collection('conversations').doc(conversationId).collection('messages').doc();
        
    batch.set(messageRef, {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    
    batch.set(fs.collection('conversations').doc(conversationId), {
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    
    await batch.commit();
  }

  Stream<QuerySnapshot> getMyConversations(String userId, {bool isDoctor = false}) {
    final fs = _firestore;
    if (fs == null) return const Stream.empty();

    return fs
        .collection('conversations')
        .where(isDoctor ? 'doctorId' : 'patientId', isEqualTo: userId)
        .snapshots();
  }
}

