import '../../domain/entities/chat_message.dart';

/// Serialization model for [ChatMessage] — local JSON + Claude API shape.
class ChatMessageModel extends ChatMessage {
  const ChatMessageModel({
    required super.id,
    required super.role,
    required super.content,
    required super.createdAt,
  });

  factory ChatMessageModel.fromEntity(ChatMessage m) => ChatMessageModel(
        id: m.id,
        role: m.role,
        content: m.content,
        createdAt: m.createdAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'role': role,
        'content': content,
        'created_at': createdAt.toIso8601String(),
      };

  factory ChatMessageModel.fromMap(Map<String, dynamic> map) => ChatMessageModel(
        id: map['id'] as String,
        role: map['role'] as String,
        content: map['content'] as String,
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  /// Format sent to the Claude API messages array.
  Map<String, dynamic> toApiMessage() => {'role': role, 'content': content};
}
