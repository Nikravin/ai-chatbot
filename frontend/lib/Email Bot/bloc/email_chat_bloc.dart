import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/message_model.dart';
import '../repository/email_chat_repository.dart';
import 'email_chat_event.dart';
import 'email_chat_state.dart';

class EmailChatBloc extends Bloc<EmailChatEvent, EmailChatState> {
  final EmailChatRepository _repository;
  
  EmailChatBloc({required EmailChatRepository repository})
      : _repository = repository,
        super(const ChatInitial()) {
    
    on<ChatStarted>(_onChatStarted);
    on<MessageSent>(_onMessageSent);
    on<MessagesLoaded>(_onMessagesLoaded);
    on<ChatCleared>(_onChatCleared);
  }

  Future<void> _onChatStarted(
    ChatStarted event,
    Emitter<EmailChatState> emit,
  ) async {
    emit(const ChatLoading());
    
    try {
      final messages = await _repository.getMessages();
      emit(ChatLoaded(messages: messages));
    } catch (e) {
      emit(ChatError(
        message: 'Failed to load chat: ${e.toString()}',
        messages: const [],
      ));
    }
  }

  Future<void> _onMessageSent(
    MessageSent event,
    Emitter<EmailChatState> emit,
  ) async {
    final currentState = state;
    List<MessageModel> currentMessages = [];
    
    if (currentState is ChatLoaded) {
      currentMessages = currentState.messages;
    } else if (currentState is ChatError) {
      currentMessages = currentState.messages;
    }

    try {
      // Emit sending state with pending message
      emit(MessageSending(
        messages: currentMessages,
        pendingMessage: event.message,
      ));

      // Send user message
      final userMessage = await _repository.sendMessage(event.message);
      final updatedMessages = [...currentMessages, userMessage];
      
      // Emit loaded state with user message and typing indicator
      emit(ChatLoaded(
        messages: updatedMessages,
        isTyping: true,
      ));

      // Get bot response
      final botMessage = await _repository.getBotResponse(event.message);
      final finalMessages = [...updatedMessages, botMessage];
      
      // Emit final state with bot response
      emit(ChatLoaded(
        messages: finalMessages,
        isTyping: false,
      ));
    } catch (e) {
      emit(ChatError(
        message: 'Failed to send message: ${e.toString()}',
        messages: currentMessages,
      ));
    }
  }

  Future<void> _onMessagesLoaded(
    MessagesLoaded event,
    Emitter<EmailChatState> emit,
  ) async {
    try {
      final messages = await _repository.getMessages();
      emit(ChatLoaded(messages: messages));
    } catch (e) {
      final currentMessages = state is ChatLoaded 
          ? (state as ChatLoaded).messages 
          : <MessageModel>[];
          
      emit(ChatError(
        message: 'Failed to reload messages: ${e.toString()}',
        messages: currentMessages,
      ));
    }
  }

  Future<void> _onChatCleared(
    ChatCleared event,
    Emitter<EmailChatState> emit,
  ) async {
    emit(const ChatLoaded(messages: []));
  }
}
