import 'package:equatable/equatable.dart';
import '../models/message_model.dart';

abstract class ChatState extends Equatable {
  const ChatState();

  @override
  List<Object?> get props => [];
}

class ChatInitial extends ChatState {
  const ChatInitial();
}

class ChatLoading extends ChatState {
  const ChatLoading();
}

class ChatLoaded extends ChatState {
  final List<MessageModel> messages;
  final bool isTyping;
  
  const ChatLoaded({
    required this.messages,
    this.isTyping = false,
  });

  ChatLoaded copyWith({
    List<MessageModel>? messages,
    bool? isTyping,
  }) {
    return ChatLoaded(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  @override
  List<Object?> get props => [messages, isTyping];
}

class ChatError extends ChatState {
  final String message;
  final List<MessageModel> messages;
  
  const ChatError({
    required this.message,
    required this.messages,
  });

  @override
  List<Object?> get props => [message, messages];
}

class MessageSending extends ChatState {
  final List<MessageModel> messages;
  final String pendingMessage;
  
  const MessageSending({
    required this.messages,
    required this.pendingMessage,
  });

  @override
  List<Object?> get props => [messages, pendingMessage];
}
