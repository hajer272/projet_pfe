enum MessageRole { user, assistant, error }

class ChatMessage {
  final String text;
  final MessageRole role;
  final DateTime createdAt;
  final bool usedDatabase;
  final String? contextType;
  final String? intent; 

  const ChatMessage({
    required this.text,
    required this.role,
    required this.createdAt,
    this.usedDatabase = false,
    this.contextType,
    this.intent,
  });

  factory ChatMessage.user(String text) => ChatMessage(
        text: text,
        role: MessageRole.user,
        createdAt: DateTime.now(),
      );

  factory ChatMessage.error(String text) => ChatMessage(
        text: text,
        role: MessageRole.error,
        createdAt: DateTime.now(),
      );

  factory ChatMessage.fromApiResponse(Map<String, dynamic> json) => ChatMessage(
        text: json['reply']?.toString() ?? '',
        role: MessageRole.assistant,
        createdAt: DateTime.now(),
        usedDatabase: json['usedDatabaseContext'] == true,
        contextType: json['contextType']?.toString(),
        intent: json['intent']?.toString(), 
      );

  Map<String, String> toHistoryEntry() => {
        'role': role == MessageRole.user ? 'user' : 'assistant',
        'content': text,
      };
}