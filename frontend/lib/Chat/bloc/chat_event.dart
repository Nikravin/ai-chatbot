import 'package:equatable/equatable.dart';

abstract class ChatEvent extends Equatable {
  const ChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends ChatEvent {
  const ChatStarted();
}

class MessageSent extends ChatEvent {
  final String message;
  
  const MessageSent(this.message);

  @override
  List<Object?> get props => [message];
}

class MessagesLoaded extends ChatEvent {
  const MessagesLoaded();
}

class MessageUpdated extends ChatEvent {
  final String messageId;
  final String newText;
  
  const MessageUpdated({
    required this.messageId,
    required this.newText,
  });

  @override
  List<Object?> get props => [messageId, newText];
}

class ChatCleared extends ChatEvent {
  const ChatCleared();
}
