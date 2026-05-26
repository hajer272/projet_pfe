import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseChatService {
  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      print("CRITICAL: FirebaseFirestore.instance failed: $e");
      return null;
    }
  }

  //ecoute en temps réel
  Stream<QuerySnapshot> getMessages(String conversationId) {
    final fs = _firestore;
    if (fs == null) {
      return Stream.error("Firebase non initialisé. Vérifiez votre configuration.");
    }
    return fs
        .collection('consultation')
        .doc(conversationId)
        .collection('messages')
        .orderBy('timestamp', descending: true)//le plus recent en haut 
        .snapshots();//c'est le mot cles qui active le tps reel
  }

  //creation de salon de discussion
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
    
    // Normalisation : On s'assure de stocker les IDs sous forme de String
    final pId = patientId.toString();
    final dId = doctorId.toString();

    final docRef = fs.collection('consultation').doc(appointmentId);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'appointmentId': appointmentId,
        'emetteur': pId,
        'recepteur': dId,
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
    final messageRef = fs.collection('consultation').doc(conversationId).collection('messages').doc();
        
    batch.set(messageRef, {
      'senderId': senderId,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    
    batch.set(fs.collection('consultation').doc(conversationId), {
      'lastMessage': text,
      'lastMessageTime': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    
    await batch.commit();
  }

  Stream<QuerySnapshot> getMyConversations(String userId, {bool isDoctor = false}) {
    final fs = _firestore;
    if (fs == null) return const Stream.empty();

    final idStr = userId.toString();
    final idInt = int.tryParse(idStr);

    // Recherche maximale : ID numérique, ID texte, Nom du docteur ou UID Firebase
    return fs
        .collection('consultation')
        .where(
          Filter.or(
            Filter('recepteur', isEqualTo: idStr),
            Filter('recepteur', isEqualTo: idInt),
            Filter('emetteur', isEqualTo: idStr),
            Filter('emetteur', isEqualTo: idInt),
            Filter('doctorName', isEqualTo: "Hajer1"),
            Filter('doctorName', isEqualTo: "Dr. Hajer1"),
            Filter('doctorUid', isEqualTo: idStr),
            Filter('patientUid', isEqualTo: idStr),
          ),
        )
        .snapshots();
  }
}

