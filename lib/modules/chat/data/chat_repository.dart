import '../../../models/chat_message.dart';
import '../../../services/analytics_service.dart';
import '../../../services/claude_service.dart';
import '../../../services/financial_session.dart';
import '../../../services/local_storage_service.dart';

class ChatRepository {
  const ChatRepository({required this.session, required this.localStorage});

  final FinancialSession session;
  final LocalStorageService localStorage;

  static const int freeMonthlyLimit = 3;

  List<ChatMessage> loadHistory() => localStorage.loadChatHistory();

  int get questionsUsed => localStorage.chatQuestionsUsedThisMonth;
  int get questionsLeft =>
      (freeMonthlyLimit - questionsUsed).clamp(0, freeMonthlyLimit);
  bool get isLimitReached => questionsLeft <= 0;

  /// Sends [allMessages] (including the new user message) to Claude.
  /// Returns the assistant's reply text.
  /// Throws [ChatLimitException] if free tier is exhausted.
  Future<String> sendMessage(List<ChatMessage> allMessages) async {
    if (isLimitReached) throw const ChatLimitException();

    final text = await ClaudeService.instance.sendMessage(
      messages: allMessages,
      profile: session.profile!,
      score: session.score,
    );

    await localStorage.incrementChatCount();
    AnalyticsService.instance.chatMessageSent(questionsLeft: questionsLeft);
    return text;
  }

  Future<void> saveHistory(List<ChatMessage> messages) async {
    await localStorage.saveChatHistory(messages);
  }

  Future<void> clearHistory() async {
    await localStorage.clearChatHistory();
  }
}

class ChatLimitException implements Exception {
  const ChatLimitException();
}
