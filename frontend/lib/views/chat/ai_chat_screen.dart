import 'package:flutter/material.dart';
import 'package:projet_pfe/core/constants/app_colors.dart';
import 'package:projet_pfe/services/chat/speech_service.dart';
import 'package:uuid/uuid.dart';
import '../../models/chat/chat_message.dart';
import '../../services/chat/ai_service.dart';

class AiChatScreen extends StatefulWidget {
  final VoidCallback? onBack;
  final String token;

  const AiChatScreen({super.key, required this.token, this.onBack});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final SpeechService _speechService = SpeechService();
  
  String _sessionId = const Uuid().v4();
  final List<ChatMessage> _messages = [];
  List<Map<String, dynamic>> _sessions = [];
  bool _isLoading = false;
  bool _isListening = false;

  final List<String> _quickSuggestions = [
    'Trouver un créneau disponible',
    'Voir mes rendez-vous',
    'Annuler mon rendez-vous',
    'Liste des docteurs',
  ];

  List<Map<String, String>> get _history => _messages
      .where((m) => m.role != MessageRole.error)
      .toList()
      .reversed
      .take(8)
      .toList()
      .reversed
      .map((m) => m.toHistoryEntry())
      .toList();

  @override
  void initState() {
    super.initState();
    _speechService.initialize();
    _loadSessions();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _speechService.dispose();
    super.dispose();
  }

  Future<void> _loadSessions() async {
    try {
      final sessions = await AiService.getSessions(widget.token);
      setState(() => _sessions = sessions);
    } catch (_) {}
  }

  Future<void> _loadHistory(String sessionId) async {
    setState(() {
      _isLoading = true;
      _sessionId = sessionId;
      _messages.clear();
    });
    
    try {
      final history = await AiService.getChatHistory(sessionId, widget.token);
      setState(() => _messages.addAll(history));
      _scrollToBottom();
    } catch (e) {
      setState(() => _messages.add(ChatMessage.error("Erreur d'historique")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _startNewChat() async {
    setState(() {
      _sessionId = const Uuid().v4();
      _messages.clear();
    });
    Navigator.pop(context); // Fermer le drawer
  }

  Future<void> _sendMessage([String? overrideText]) async {
    final text = overrideText ?? _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    _controller.clear();
    setState(() {
      _messages.add(ChatMessage.user(text));
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await AiService.sendMessage(
        question: text,
        sessionId: _sessionId,
        token: widget.token,
        history: _history,
      );
      setState(() => _messages.add(reply));
      
      // Si c'est le premier message, on rafraîchit la liste des sessions
      if (_messages.length <= 2) _loadSessions();
      
    } catch (e) {
      setState(() => _messages.add(
            ChatMessage.error(e.toString().replaceFirst('Exception: ', '')),
          ));
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _speechService.stopListening();
      setState(() => _isListening = false);
      return;
    }

    final ok = await _speechService.initialize();
    if (!ok) return;

    setState(() => _isListening = true);
    await _speechService.startListening(
      onResult: (text) => _controller.text = text,
      onDone: () {
        setState(() => _isListening = false);
        if (_controller.text.isNotEmpty) _sendMessage();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              )
            : null,
        title: const Text('Assistant IA'),
        centerTitle: true,
      ),
      endDrawer: _buildDrawer(),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: _messages.length + (_isLoading ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i == _messages.length) return _buildTypingIndicator();
                      return _MessageBubble(message: _messages[i]);
                    },
                  ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: AppColors.primary_color),
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.smart_toy, color: Colors.white, size: 40),
                  SizedBox(height: 10),
                  Text('Historique', style: TextStyle(color: Colors.white, fontSize: 20)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('Nouvelle discussion'),
            onTap: _startNewChat,
          ),
          const Divider(),
          Expanded(
            child: _sessions.isEmpty
                ? const Center(child: Text('Aucun historique'))
                : ListView.builder(
                    itemCount: _sessions.length,
                    itemBuilder: (context, i) {
                      final s = _sessions[i];
                      final isCurrent = s['sessionId'] == _sessionId;
                      return ListTile(
                        leading: Icon(Icons.chat_bubble_outline, 
                            color: isCurrent ? Theme.of(context).primaryColor : null),
                        title: Text(s['title'] ?? 'Discussion', maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(_formatDate(s['createdAt'])),
                        selected: isCurrent,
                        onTap: () {
                          _loadHistory(s['sessionId']);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    final date = DateTime.parse(dateStr).toLocal();
    return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }

  Widget _buildEmptyState() {// Affiché avant la première interaction
    return Column(
      children: [
        const SizedBox(height: 32),
        Icon(Icons.smart_toy_outlined, size: 56, color: Colors.grey.shade300),
        const SizedBox(height: 12),
        const Text('Comment puis-je vous aider ?', style: TextStyle(fontSize: 16)),
        const SizedBox(height: 24),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickSuggestions
                    .map((s) => _SuggestionChip(
                          label: s,
                          onTap: () => _sendMessage(s),
                        ))
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypingIndicator() {// Affiché pendant que l'IA "réfléchit"
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary_color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const _TypingDots(),
      ),
    );
  }

  Widget _buildInputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: 'Posez votre question...',
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: AppColors.primary_color,
                      width: 2,
                    ),
                  ),
                ),
                onSubmitted: _isLoading ? null : (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _isLoading ? null : _toggleListening,
              icon: Icon(
                _isListening ? Icons.mic : Icons.mic_none,
                color: _isListening ? Colors.red : AppColors.primary_color,
              ),
            ),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primary_color,
              ),
              onPressed: _isLoading ? null : _sendMessage,
              icon: const Icon(Icons.send_rounded, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _SendingDots extends StatefulWidget {
  const _SendingDots();
  @override
  State<_SendingDots> createState() => _SendingDotsState();
}

class _SendingDotsState extends State<_SendingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addListener(() {
        setState(() => _dotCount = (_ctrl.value * 3).floor() + 1);
      });
    _ctrl.repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      '.' * _dotCount,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {// Affiché dans l'état vide pour suggérer des questions courantes
  final String label;
  final VoidCallback onTap;
  const _SuggestionChip({required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.Textsecondary_color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, color: AppColors.Textsecondary_color)),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {// Affiché pour chaque message de l'utilisateur ou de l'IA
  final ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == MessageRole.user;
    final theme = Theme.of(context);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isUser ? AppColors.primary_color : AppColors.primary_color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(message.text, style: TextStyle(color: isUser ? Colors.white : null)),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();
  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        int dots = (_ctrl.value * 3).floor() + 1;
        return Text(
          '\u2022' * dots + ' ' * (3 - dots),
          style: const TextStyle(
            fontSize: 20,
            color: AppColors.primary_color,
            letterSpacing: 4,
          ),
        );
      },
    );
  }
}