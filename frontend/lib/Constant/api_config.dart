class ApiConfig {

  static const String baseUrl = 'http://10.0.2.2:8000';
  
  static const Duration requestTimeout = Duration(seconds: 30);
  
  static const Map<String, String> headers = {
    'Accept': 'application/json',
  };
  
  static String getChatUrl(String userMessage) {
    const String generateEndpoint = '/generate';
    final encodedMessage = Uri.encodeComponent(userMessage);
    return '$baseUrl$generateEndpoint?prompt=$encodedMessage';
  }
  
  static String getemailUrl(String userMessage) {
    const String generateEndpoint = '/email';
    final encodedMessage = Uri.encodeComponent(userMessage);
    return '$baseUrl$generateEndpoint?subject=$encodedMessage';
  }
}
