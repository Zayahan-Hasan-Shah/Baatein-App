import 'package:baatein_app/models/message_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class ChatService {
  static final Box _chatBox = Hive.box('chats');

  static List<MessageModel> getMessages(String chatId) {
    return (_chatBox.get(chatId, defaultValue: <MessageModel>[]) as List)
        .cast<MessageModel>();
  }

  static Future<void> sendMessage(String chatId, MessageModel message) async {
    final messages = getMessages(chatId);
    messages.add(message);
    await _chatBox.put(chatId, messages);
  }

  static String generateChatId(String email1, String email2) {
    final emails = [email1, email2]..sort();
    return emails.join('_');
  }
}
