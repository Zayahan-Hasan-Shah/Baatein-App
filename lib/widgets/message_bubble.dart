// widgets/message_bubble.dart
import 'package:baatein_app/models/message_model.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'document_preview.dart';
import 'voice_message_player.dart';

class MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool isMe;
  const MessageBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isMe
                ? [Colors.pink.shade400, Colors.purple.shade400]
                : [Colors.white.withOpacity(0.1), Colors.white.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.type == MessageType.text)
              Text(message.content, style: const TextStyle(color: Colors.white)),
            if (message.type == MessageType.voice)
              VoiceMessagePlayer(audioPath: message.content),
            if (message.type == MessageType.document)
              DocumentPreview(fileName: message.fileName!, filePath: message.content),
            Text(
              "${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}",
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}