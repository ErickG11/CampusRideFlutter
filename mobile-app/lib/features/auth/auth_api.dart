import '../../core/services/auth_service.dart';

class AuthApi {
  static Future<String> login({
    required String username,
    required String password,
  }) {
    return AuthService.login(username: username, password: password);
  }

  static Future<Map<String, dynamic>> me({required String token}) {
    return AuthService.me(token: token);
  }
}
