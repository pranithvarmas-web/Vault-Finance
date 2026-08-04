import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';

part 'chat_event.dart';
part 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  ChatBloc(this._repository) : super(const ChatInitial()) {
    on<ChatLoaded>(_onLoaded);
    on<ChatMessageSent>(_onMessageSent);
    on<ChatCleared>(_onCleared);
  }

  final ChatRepository _repository;

  void _onLoaded(ChatLoaded event, Emitter<ChatState> emit) {
    final history = _repository.loadHistory();
    emit(ChatReady(messages: history, questionsLeft: _repository.questionsLeft));
  }

  Future<void> _onMessageSent(
    ChatMessageSent event,
    Emitter<ChatState> emit,
  ) async {
    final current = state as ChatReady;

    if (_repository.isLimitReached) {
      emit(current.copyWith(error: 'limit'));
      return;
    }

    final userMsg = ChatMessage(
      id: '${DateTime.now().millisecondsSinceEpoch}',
      role: 'user',
      content: event.text.trim(),
      createdAt: DateTime.now(),
    );

    final withUser = [...current.messages, userMsg];

    emit(current.copyWith(
      messages: withUser,
      isResponding: true,
      clearError: true,
    ));

    try {
      final responseText = await _repository.sendMessage(withUser);

      final aiMsg = ChatMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_ai',
        role: 'assistant',
        content: responseText,
        createdAt: DateTime.now(),
      );

      final allMessages = [...withUser, aiMsg];
      await _repository.saveHistory(allMessages);

      emit(ChatReady(
        messages: allMessages,
        questionsLeft: _repository.questionsLeft,
      ));
    } on ChatLimitException {
      emit(current.copyWith(
        messages: withUser,
        isResponding: false,
        error: 'limit',
      ));
    } catch (e) {
      emit(ChatReady(
        messages: withUser,
        questionsLeft: current.questionsLeft,
        isResponding: false,
        error: _friendlyError(e.toString()),
      ));
    }
  }

  Future<void> _onCleared(ChatCleared event, Emitter<ChatState> emit) async {
    await _repository.clearHistory();
    emit(ChatReady(messages: const [], questionsLeft: _repository.questionsLeft));
  }

  String _friendlyError(String raw) {
    if (raw.contains('network') ||
        raw.contains('SocketException') ||
        raw.contains('connection')) {
      return 'No internet connection.';
    }
    if (raw.contains('429') || raw.contains('rate')) {
      return 'Too many requests. Please wait a moment.';
    }
    return 'Something went wrong. Please try again.';
  }
}
