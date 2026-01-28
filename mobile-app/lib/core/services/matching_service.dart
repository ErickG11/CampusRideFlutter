import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class MatchingService {
  static Future<List<dynamic>> findMatches({
    required String token,
    required String origin,
    required String destination,
    required DateTime departureTimeUtc,
    int windowMinutes = 60, // lo explico abajo
  }) async {
    final url = Uri.parse("${ApiConfig.matchingBase}${ApiConfig.matchingPath}");

    final payload = {
      "origin": origin,
      "destination": destination,
      "departure_time": departureTimeUtc.toIso8601String(),
      "window_minutes": windowMinutes,
    };

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(payload),
    );

    if (res.statusCode != 200) {
      throw Exception("Matching failed: ${res.body}");
    }

    final data = jsonDecode(res.body);
    if (data is List) return data;
    return [];
  }
}
