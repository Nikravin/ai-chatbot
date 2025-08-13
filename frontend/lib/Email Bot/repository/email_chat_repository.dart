import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message_model.dart';
import '../../Constant/api_config.dart';

abstract class EmailChatRepository {
  Future<List<MessageModel>> getMessages();
  Future<MessageModel> sendMessage(String message);
  Future<MessageModel> getBotResponse(String userMessage);
  Stream<List<MessageModel>> messagesStream();
  void dispose();
}

class EmailChatRepositoryImpl implements EmailChatRepository {
  final List<MessageModel> _messages = [];
  int _messageIdCounter = 0;
  final http.Client _httpClient = http.Client();

  @override
  Future<List<MessageModel>> getMessages() async {
    return List.from(_messages);
  }

  @override
  Future<MessageModel> sendMessage(String message) async {
    final userMessage = MessageModel(
      id: (_messageIdCounter++).toString(),
      text: message,
      date: DateTime.now(),
      isSentByMe: true,
      status: MessageStatus.sent,
    );

    _messages.add(userMessage);
    return userMessage;
  }

  @override
  Future<MessageModel> getBotResponse(String userMessage) async {
    try {
      // Make GET HTTP request to FastAPI backend
      final chatUrl = ApiConfig.getemailUrl(userMessage);

      print('Making request to: $chatUrl'); // Debug log

      final response = await _httpClient.get(
        Uri.parse(chatUrl),
        headers: ApiConfig.headers,
      );

      if (response.statusCode == 200) {
        print('Response body: ${response.body}'); // Debug log

        // Extract bot response from API response
        String botResponseText;

        try {
          final responseData = json.decode(response.body);

          if (responseData is Map<String, dynamic>) {
            // Handle different possible response structures from FastAPI
            botResponseText = responseData['response'];
          } else if (responseData is String) {
            botResponseText = responseData;
          } else {
            botResponseText =
                'Sorry, I received an unexpected response format.';
          }
        } catch (jsonError) {
          // If JSON parsing fails, treat response body as plain text
          botResponseText = response.body.isNotEmpty
              ? response.body
              : 'Sorry, I received an empty response.';
        }

        final botMessage = MessageModel(
          id: (_messageIdCounter++).toString(),
          text: botResponseText,
          date: DateTime.now(),
          isSentByMe: false,
          status: MessageStatus.sent,
        );

        _messages.add(botMessage);
        return botMessage;
      } else {
        // Handle HTTP error responses
        String errorMessage;
        try {
          final errorData = json.decode(response.body);
          errorMessage =
              errorData['detail'] ??
              errorData['message'] ??
              'Server error: ${response.statusCode}';
        } catch (e) {
          errorMessage =
              'Server error: ${response.statusCode} - ${response.reasonPhrase}';
        }

        final errorBotMessage = MessageModel(
          id: (_messageIdCounter++).toString(),
          text: 'Sorry, I encountered an error: $errorMessage',
          date: DateTime.now(),
          isSentByMe: false,
          status: MessageStatus.failed,
        );

        _messages.add(errorBotMessage);
        return errorBotMessage;
      }
    } catch (e) {
      // Handle network or other errors
      String errorText;

      if (e.toString().contains('timeout')) {
        errorText =
            'Sorry, the request timed out. Please check your connection and try again.';
      } else if (e.toString().contains('SocketException') ||
          e.toString().contains('HandshakeException')) {
        errorText =
            'Sorry, I cannot connect to the server. Please check if the backend is running.';
      } else {
        errorText = 'Sorry, something went wrong: ${e.toString()}';
      }

      final errorBotMessage = MessageModel(
        id: (_messageIdCounter++).toString(),
        text: errorText,
        date: DateTime.now(),
        isSentByMe: false,
        status: MessageStatus.failed,
      );

      _messages.add(errorBotMessage);
      return errorBotMessage;
    }
  }

  @override
  Stream<List<MessageModel>> messagesStream() {
    // In a real app, this would connect to a real-time stream
    return Stream.fromFuture(getMessages());
  }

  @override
  void dispose() {
    _httpClient.close();
  }
}
