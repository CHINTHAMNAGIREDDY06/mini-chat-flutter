import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatefulWidget {
  const MiniChatApp({super.key});

  @override
  State<MiniChatApp> createState() => _MiniChatAppState();
}

class _MiniChatAppState extends State<MiniChatApp> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: ChatScreen(
        isDarkMode: _isDarkMode,
        onThemeChanged: _toggleTheme,
      ),
    );
  }
}

class ChatMessage {
  ChatMessage({
    required this.english,
    required this.telugu,
    required this.isMe,
    required this.time,
    this.showTelugu = false,
  });

  final String english;
  final String telugu;
  final bool isMe;
  final DateTime time;
  bool showTelugu;
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final VoidCallback onThemeChanged;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late final List<ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _messages = [
      ChatMessage(
        english: 'Good morning!',
        telugu: 'శుభోదయం!',
        isMe: false,
        time: now.subtract(const Duration(minutes: 5)),
      ),
      ChatMessage(
        english: 'How are you?',
        telugu: 'మీరు ఎలా ఉన్నారు?',
        isMe: true,
        time: now.subtract(const Duration(minutes: 4)),
      ),
      ChatMessage(
        english: 'I am fine, thank you.',
        telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
        isMe: false,
        time: now.subtract(const Duration(minutes: 3)),
      ),
      ChatMessage(
        english: 'Are you coming to the meeting?',
        telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
        isMe: false,
        time: now.subtract(const Duration(minutes: 2)),
      ),
      ChatMessage(
        english: 'Yes, I will be there at 10.',
        telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
        isMe: true,
        time: now,
      ),
    ];
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(
        ChatMessage(
          english: text,
          // No translation service is used. User-created messages retain
          // their original text in both display modes.
          telugu: text,
          isMe: true,
          time: DateTime.now(),
        ),
      );
    });

    _messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _toggleTranslation(int index) {
    setState(() {
      _messages[index].showTelugu = !_messages[index].showTelugu;
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mini Chat',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('Online', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle theme',
            onPressed: widget.onThemeChanged,
            icon: Icon(
              widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return MessageBubble(
                  message: message,
                  onTranslate: () => _toggleTranslation(index),
                );
              },
            ),
          ),
          MessageComposer(
            controller: _messageController,
            onSend: _sendMessage,
          ),
        ],
      ),
    );
  }
}

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  final ChatMessage message;
  final VoidCallback onTranslate;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment:
          message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        decoration: BoxDecoration(
          color: message.isMe
              ? colors.primaryContainer
              : colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.showTelugu ? message.telugu : message.english,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: onTranslate,
                  style: TextButton.styleFrom(
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 6,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    message.showTelugu ? 'Show English' : 'Translate',
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  TimeOfDay.fromDateTime(message.time).format(context),
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class MessageComposer extends StatelessWidget {
  const MessageComposer({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: 'Send message',
              onPressed: onSend,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}
