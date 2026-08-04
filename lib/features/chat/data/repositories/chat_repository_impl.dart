import '../../../../core/services/analytics_service.dart';
import '../../../../core/services/financial_session.dart';
import '../../../../shared/data/datasources/local_storage_service.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/claude_remote_data_source.dart';
import '../models/chat_message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._remote,
    this._session,
    this._localStorage,
    this._analytics,
  );

  final ClaudeRemoteDataSource _remote;
  final FinancialSession _session;
  final LocalStorageService _localStorage;
  final AnalyticsService _analytics;

  @override
  List<ChatMessage> loadHistory() => _localStorage
      .loadChatHistory()
      .map<ChatMessage>((m) => ChatMessageModel.fromMap(m))
      .toList();

  @override
  int get questionsUsed => _localStorage.chatQuestionsUsedThisMonth;

  @override
  int get questionsLeft => (ChatRepository.freeMonthlyLimit - questionsUsed)
      .clamp(0, ChatRepository.freeMonthlyLimit);

  @override
  bool get isLimitReached => questionsLeft <= 0;

  @override
  Future<String> sendMessage(List<ChatMessage> allMessages) async {
    if (isLimitReached) throw const ChatLimitException();

    final text = await _remote.sendMessage(
      messages: allMessages,
      profile: _session.profile!,
      score: _session.score,
    );

    await _localStorage.incrementChatCount();
    _analytics.chatMessageSent(questionsLeft: questionsLeft);
    return text;
  }

  @override
  Future<void> saveHistory(List<ChatMessage> messages) async {
    await _localStorage.saveChatHistory(
      messages.map((m) => ChatMessageModel.fromEntity(m).toMap()).toList(),
    );
  }

  @override
  Future<void> clearHistory() async {
    await _localStorage.clearChatHistory();
  }
}
