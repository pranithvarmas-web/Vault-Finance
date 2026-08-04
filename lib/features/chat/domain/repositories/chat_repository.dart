import '../entities/chat_message.dart';

/// Contract for the AI CFO chat. The stateful, multi-method surface (history +
/// quota + send) is exposed directly to the bloc rather than split into many
/// tiny use cases.
abstract class ChatRepository {
  static const int freeMonthlyLimit = 3;

  List<ChatMessage> loadHistory();

  int get questionsUsed;
  int get questionsLeft;
  bool get isLimitReached;

  /// Sends [allMessages] (including the new user message) to the AI CFO and
  /// returns the assistant's reply. Throws [ChatLimitException] if the free
  /// tier is exhausted.
  Future<String> sendMessage(List<ChatMessage> allMessages);

  Future<void> saveHistory(List<ChatMessage> messages);
  Future<void> clearHistory();
}

class ChatLimitException implements Exception {
  const ChatLimitException();
}
