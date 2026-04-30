class AiSession {
  final int id;
  final String sessionId;
  final String title;
  final DateTime createdAt;
  final List<AiConversation> conversations;

  const AiSession({
    required this.id,
    required this.sessionId,
    required this.title,
    required this.createdAt,
    this.conversations = const [],
  });

  factory AiSession.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    final convData = attrs['ai_conversations']?['data'] as List<dynamic>? ?? [];
    return AiSession(
      id: json['id'] ?? 0,
      sessionId: attrs['sessionId'] ?? '',
      title: attrs['title'] ?? 'Discussion',
      createdAt: DateTime.tryParse(attrs['createdAt'] ?? '') ?? DateTime.now(),
      conversations: convData
          .map((c) => AiConversation.fromJson(c))
          .toList(),
    );
  }

  /// Utilisé par le Drawer (liste des sessions sans conversations)
  factory AiSession.fromMap(Map<String, dynamic> map) {
    return AiSession(
      id: map['id'] ?? 0,
      sessionId: map['sessionId'] ?? '',
      title: map['title'] ?? 'Discussion',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sessionId': sessionId,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
      };

  @override
  String toString() => 'AiSession(id: $id, sessionId: $sessionId, title: $title)';
}

// ─────────────────────────────────────────────
// Modèle d'une conversation au sein d'une session
// ─────────────────────────────────────────────
class AiConversation {
  final int id;
  final String sessionId;
  final String question;
  final String answer;
  final bool usedDatabaseContext;
  final String contextType;
  final String? model;
  final int tokensUsed;
  final DateTime createdAt;

  const AiConversation({
    required this.id,
    required this.sessionId,
    required this.question,
    required this.answer,
    this.usedDatabaseContext = false,
    this.contextType = 'none',
    this.model,
    this.tokensUsed = 0,
    required this.createdAt,
  });

  factory AiConversation.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    return AiConversation(
      id: json['id'] ?? 0,
      sessionId: attrs['sessionId'] ?? '',
      question: attrs['question'] ?? '',
      answer: attrs['answer'] ?? '',
      usedDatabaseContext: attrs['usedDatabaseContext'] ?? false,
      contextType: attrs['contextType'] ?? 'none',
      model: attrs['model'],
      tokensUsed: attrs['tokensUsed'] ?? 0,
      createdAt: DateTime.tryParse(attrs['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sessionId': sessionId,
        'question': question,
        'answer': answer,
        'usedDatabaseContext': usedDatabaseContext,
        'contextType': contextType,
        'model': model,
        'tokensUsed': tokensUsed,
        'createdAt': createdAt.toIso8601String(),
      };
}
