class ApiConstants {
  // Android emulator: 10.0.2.2:8000
  // Chrome / web: localhost:8000
  // Physical device: machine's LAN IP
  static const String baseUrl = 'http://localhost:8000/api/v1';

  static const String register = '/register';
  static const String login = '/login';
  static const String logout = '/logout';
  static const String tasks = '/tasks';
}
