class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'http://flutter-api-1.runasp.net';

  // Auth endpoints
  static const String register = '/api/Auth/register';
  static const String login = '/api/Auth/login';

  // Categories endpoints
  static const String categories = '/api/Categories';
  static String categoryById(int id) => '/api/Categories/$id';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 20);
}