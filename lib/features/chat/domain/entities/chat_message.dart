import 'package:equatable/equatable.dart';

/// A single message in the AI CFO conversation. Pure domain entity.
class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime createdAt;

  bool get isUser => role == 'user';

  @override
  List<Object?> get props => [id, role, content, createdAt];
}
