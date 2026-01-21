import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _kToken = "jwt_token";

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _kToken, value: token);
  }

  static Future<String?> getToken() async {
    return await _storage.read(key: _kToken);
  }

  static Future<void> clear() async {
    await _storage.delete(key: _kToken);
  }
}
