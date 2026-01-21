import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class MatchingService {
  static Future<List<dynamic>> findMatches({
    required String token,
    required String origin,
    required String destination,
    required String departureTimeUtcIsoZ,
    required int windowMinutes,
  }) async {
    final url = Uri.parse("${ApiConfig.matchingBase}${ApiConfig.matchingPath}");

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "origin": origin,
        "destination": destination,
        "departure_time": departureTimeUtcIsoZ,
        "window_minutes": windowMinutes,
      }),
    );

    if (res.statusCode != 200) {
      throw Exception("Matching failed: ${res.body}");
    }

    final data = jsonDecode(res.body);
    if (data is List) return data;
    return [];
  }
}
