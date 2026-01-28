import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _key = "jwt_token";

  static Future<void> saveToken(String token) async {
    await _storage.write(key: _key, value: token);
  }

  static Future<String?> getToken() async {
    return _storage.read(key: _key);
  }

  // ✅ método recomendado (el que uso en los ejemplos)
  static Future<void> clearToken() async {
    await _storage.delete(key: _key);
  }

  // ✅ alias por si en alguna pantalla te quedó TokenStorage.clear()
  static Future<void> clear() async {
    await clearToken();
  }
}
