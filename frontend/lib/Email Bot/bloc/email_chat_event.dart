import 'package:equatable/equatable.dart';

abstract class EmailChatEvent extends Equatable {
  const EmailChatEvent();

  @override
  List<Object?> get props => [];
}

class ChatStarted extends EmailChatEvent {
  const ChatStarted();
}

class MessageSent extends EmailChatEvent {
  final String message;
  
  const MessageSent(this.message);

  @override
  List<Object?> get props => [message];
}

class MessagesLoaded extends EmailChatEvent {
  const MessagesLoaded();
}

class MessageUpdated extends EmailChatEvent {
  final String messageId;
  final String newText;
  
  const MessageUpdated({
    required this.messageId,
    required this.newText,
  });

  @override
  List<Object?> get props => [messageId, newText];
}

class ChatCleared extends EmailChatEvent {
  const ChatCleared();
}
