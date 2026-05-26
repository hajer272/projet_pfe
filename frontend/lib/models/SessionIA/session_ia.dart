class SessionIA {
  final int id;
  final String identifiantSession;
  final String titre;
  final DateTime createdAt;
  final List<ConversationIA> conversations;

  const SessionIA({
    required this.id,
    required this.identifiantSession,
    required this.titre,
    required this.createdAt,
    this.conversations = const [],
  });

  factory SessionIA.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    final convData = (attrs['conversations_ia']?['data'] as List<dynamic>?) ?? 
                     (attrs['ai_conversations']?['data'] as List<dynamic>?) ?? [];
    return SessionIA(
      id: json['id'] ?? 0,
      identifiantSession: attrs['identifiant_session'] ?? attrs['sessionId'] ?? '',
      titre: attrs['titre'] ?? attrs['title'] ?? 'Discussion',
      createdAt: DateTime.tryParse(attrs['createdAt'] ?? '') ?? DateTime.now(),
      conversations: convData
          .map((c) => ConversationIA.fromJson(c))
          .toList(),
    );
  }

  factory SessionIA.fromMap(Map<String, dynamic> map) {
    return SessionIA(
      id: map['id'] ?? 0,
      identifiantSession: map['identifiant_session'] ?? map['sessionId'] ?? '',
      titre: map['titre'] ?? map['title'] ?? 'Discussion',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'identifiant_session': identifiantSession,
        'titre': titre,
        'createdAt': createdAt.toIso8601String(),
      };
}

class ConversationIA {
  final int id;
  final String identifiantSession;
  final String question;
  final String reponse;
  final bool contexteBaseDonneesUtilise;
  final String typeContexte;
  final String? model;
  final int jetonsUtilises;
  final DateTime createdAt;

  const ConversationIA({
    required this.id,
    required this.identifiantSession,
    required this.question,
    required this.reponse,
    this.contexteBaseDonneesUtilise = false,
    this.typeContexte = 'none',
    this.model,
    this.jetonsUtilises = 0,
    required this.createdAt,
  });

  factory ConversationIA.fromJson(Map<String, dynamic> json) {
    final attrs = json['attributes'] ?? json;
    return ConversationIA(
      id: json['id'] ?? 0,
      identifiantSession: attrs['identifiant_session'] ?? attrs['sessionId'] ?? '',
      question: attrs['question'] ?? '',
      reponse: attrs['reponse'] ?? attrs['answer'] ?? '',
      contexteBaseDonneesUtilise: attrs['contexte_base_donnees_utilise'] ?? attrs['usedDatabaseContext'] ?? false,
      typeContexte: attrs['type_contexte'] ?? attrs['contextType'] ?? 'none',
      model: attrs['model'],
      jetonsUtilises: attrs['jetons_utilises'] ?? attrs['tokensUsed'] ?? 0,
      createdAt: DateTime.tryParse(attrs['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'identifiant_session': identifiantSession,
        'question': question,
        'reponse': reponse,
        'contexte_base_donnees_utilise': contexteBaseDonneesUtilise,
        'type_contexte': typeContexte,
        'model': model,
        'jetons_utilises': jetonsUtilises,
        'createdAt': createdAt.toIso8601String(),
      };
}
