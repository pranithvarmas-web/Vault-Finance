part of 'chat_bloc.dart';

abstract class ChatEvent {
  const ChatEvent();
}

class ChatLoaded extends ChatEvent {
  const ChatLoaded();
}

class ChatMessageSent extends ChatEvent {
  const ChatMessageSent(this.text);
  final String text;
}

class ChatCleared extends ChatEvent {
  const ChatCleared();
}
