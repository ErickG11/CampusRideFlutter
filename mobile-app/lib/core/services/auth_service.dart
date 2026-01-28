import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AuthService {
  static Future<String> login({
    required String username,
    required String password,
  }) async {
    final url = Uri.parse("${ApiConfig.authBase}${ApiConfig.loginPath}");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"username": username, "password": password}),
    );

    if (res.statusCode != 200) {
      throw Exception("Login failed: ${res.body}");
    }

    final data = jsonDecode(res.body);
    final token = data["access_token"] ?? data["token"];
    if (token == null) throw Exception("Token missing in response");
    return token.toString();
  }

  static Future<Map<String, dynamic>> me({required String token}) async {
    final url = Uri.parse("${ApiConfig.authBase}${ApiConfig.mePath}");
    final res = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) {
      throw Exception("Me failed: ${res.body}");
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}
