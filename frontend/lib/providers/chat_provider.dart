import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:projet_pfe/services/chat/firebase_chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseChatService _chatService = FirebaseChatService();
  
  String? _currentConversationId;

  String? get currentConversationId => _currentConversationId;

  Stream<QuerySnapshot> getMessages(String conversationId) {
    return _chatService.getMessages(conversationId);
  }

  Stream<QuerySnapshot> getMyConversations(String userId, {bool isDoctor = false}) {
    return _chatService.getMyConversations(userId, isDoctor: isDoctor);
  }

  Future<String> createOrGetConversation({
    required String appointmentId,
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    String? patientUid,
    String? doctorUid,
  }) async {
    final convId = await _chatService.createOrGetConversation(
      appointmentId: appointmentId,
      patientId: patientId,
      doctorId: doctorId,
      patientName: patientName,
      doctorName: doctorName,
      patientUid: patientUid,
      doctorUid: doctorUid,
    );
    _currentConversationId = convId;
    notifyListeners();
    return convId;
  }

  Future<void> sendMessage({
    required String conversationId, 
    required String senderId, 
    required String text
  }) async {
    await _chatService.sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      text: text,
    );
  }
}
