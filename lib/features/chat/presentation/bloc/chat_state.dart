part of 'chat_bloc.dart';

abstract class ChatState {
  const ChatState();
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatReady extends ChatState {
  const ChatReady({
    required this.messages,
    required this.questionsLeft,
    this.isResponding = false,
    this.error,
  });

  final List<ChatMessage> messages;
  final int questionsLeft;
  final bool isResponding;
  final String? error; // 'limit' | human-readable error text

  bool get hasMessages => messages.isNotEmpty;

  ChatReady copyWith({
    List<ChatMessage>? messages,
    int? questionsLeft,
    bool? isResponding,
    String? error,
    bool clearError = false,
  }) =>
      ChatReady(
        messages: messages ?? this.messages,
        questionsLeft: questionsLeft ?? this.questionsLeft,
        isResponding: isResponding ?? this.isResponding,
        error: clearError ? null : (error ?? this.error),
      );
}
