import 'package:baatein_app/models/message_model.dart';
import 'package:baatein_app/services/chat_service.dart';
import 'package:baatein_app/services/file_service.dart';
import 'package:baatein_app/widgets/message_bubble.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';

class ChatScreen extends StatefulWidget {
  final String chatId;
  final String reciepientName;
  const ChatScreen({
    super.key,
    required this.chatId,
    required this.reciepientName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  final _record = AudioRecorder();
  final _player = AudioPlayer();
  String? _recordingPath;
  List<MessageModel> _messages = [];
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  void _loadMessages() {
    setState(() {
      _messages = ChatService.getMessages(widget.chatId);
    });
  }

  void _sendText() {
    if (_textController.text.trim().isEmpty) return;
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: "current_user",
      content: _textController.text,
      type: MessageType.text,
      timestamp: DateTime.now(),
    );
    ChatService.sendMessage(widget.chatId, msg);
    _textController.clear();
    _loadMessages();
  }

  void _startRecording() async {
    if (await _record.hasPermission()) {
      final directory = await getTemporaryDirectory();
    final path = '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _record.start(
        path: path,
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
      );
      setState(() => _isRecording = true);
    }
  }

  void _stopRecording() async {
    final path = await _record.stop();
    setState(() => _isRecording = false);
    if (path != null) {
      final msg = MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: "current_user",
        content: path,
        type: MessageType.voice,
        timestamp: DateTime.now(),
      );
      ChatService.sendMessage(widget.chatId, msg);
      _loadMessages();
    }
  }

  void _sendDocument() async {
    final file = await FileService.pickFile();
    if (file == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("File > 5MB or not selected")),
      );
      return;
    }
    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: "current_user",
      content: file['path']!,
      type: MessageType.document,
      fileName: file['name'],
      timestamp: DateTime.now(),
    );
    ChatService.sendMessage(widget.chatId, msg);
    _loadMessages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.reciepientName,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.pink, Colors.purple]),
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1a1a2e), Color(0xFF0f0f1e)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) => MessageBubble(
                    message: _messages[i],
                    isMe: _messages[i].senderId == "current_user",
                  ),
                ),
              ),
              _inputBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.attach_file, color: Colors.pink),
            onPressed: _sendDocument,
          ),
          if (!_isRecording)
            Expanded(
              child: TextField(
                controller: _textController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Type a message...",
                  hintStyle: const TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.1),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          if (_isRecording)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text("Recording...", style: TextStyle(color: Colors.red)),
            ),
          GestureDetector(
            onTapDown: (_) =>
                _isRecording ? _stopRecording() : _startRecording(),
            onTapUp: (_) => _isRecording ? null : null,
            child: CircleAvatar(
              backgroundColor: _isRecording ? Colors.red : Colors.pink,
              child: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: Colors.purple,
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _sendText,
            ),
          ),
        ],
      ),
    );
  }
}
