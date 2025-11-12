import 'package:hive/hive.dart';
part 'message_model.g.dart';

enum MessageType { text, voice, document }

@HiveType(typeId: 1)
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final MessageType type;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String? fileName;

  @HiveField(6)
  final String? filePath;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.content,
    required this.type,
    required this.timestamp,
    this.fileName,
    this.filePath,
  });
}

@HiveType(typeId: 2)
class MessageTypeAdapter extends TypeAdapter<MessageType> {
  @override
  final int typeId = 2;

  @override
  MessageType read(BinaryReader reader) =>
      MessageType.values[reader.readByte()];

  @override
  void write(BinaryWriter writer, MessageType obj) =>
      writer.writeByte(obj.index);
}
