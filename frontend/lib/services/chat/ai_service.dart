import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/chat/chat_message.dart';

class AiService {
  static String get _baseUrl {
    if (kIsWeb) {
      return 'http://localhost:1337/api';
    } else {
      return 'http://192.168.1.16:1337/api';
    }
  }
  static const Duration _timeout = Duration(seconds: 45);

  static Future<ChatMessage> sendMessage({
    required String question,
    required String sessionId,
    required String token,
    List<Map<String, String>> history = const [],
  }) async {
    final response = await http
        .post(//envoie de rq post
          Uri.parse('$_baseUrl/agent-ia/chat'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'question': question,
            'sessionId': sessionId,
            'conversationHistory': history,
          }),
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      try {
        final bodyDecoded = jsonDecode(response.body);
        print('DEBUG AI RESPONSE: $bodyDecoded');
        return ChatMessage.fromApiResponse(bodyDecoded as Map<String, dynamic>);
      } catch (e, stacktrace) {
        print('DEBUG AI PARSING ERROR: $e');
        print(stacktrace);
        throw Exception('Erreur de format de réponse : $e');
      }
    }
    throw Exception('Erreur serveur : ${response.statusCode} - ${response.body}');
  }

  // Récupérer la liste des sessions (conversations) de l'utilisateur
  static Future<List<Map<String, dynamic>>> getSessions(String token) async {
    final response = await http
        .get(
          Uri.parse('$_baseUrl/agent-ia/sessions'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  // Récupérer l'historique des messages d'une session précise
  static Future<List<ChatMessage>> getChatHistory(String sessionId, String token) async {
    final response = await http
        .get(
          Uri.parse('$_baseUrl/agent-ia/historique/$sessionId'),
          headers: {'Authorization': 'Bearer $token'},
        )
        .timeout(_timeout);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)['data'] as List;
      final List<ChatMessage> history = [];
      for (var m in data) {
        if (m['question'] != null) {
          history.add(ChatMessage(
            text: m['question'],
            role: MessageRole.user,
            createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
          ));
        }
        if (m['answer'] != null) {
          history.add(ChatMessage(
            text: m['answer'],
            role: MessageRole.assistant,
            createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
            contextType: m['contextType'],
          ));
        }
      }
      return history;
    }
    return [];
  }
}