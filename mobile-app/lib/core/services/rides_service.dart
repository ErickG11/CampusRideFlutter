import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class RidesService {
  static Future<Map<String, dynamic>> createRide({
    required String token,
    required String campusFrom,
    required String sectorTo,
    required String departureTimeUtcIsoZ,
    required int seatsTotal,
    required String carBrand,
    required String plate,
  }) async {
    final url = Uri.parse("${ApiConfig.ridesBase}${ApiConfig.createRidePath}");

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({
        "campus_from": campusFrom,
        "sector_to": sectorTo,
        "departure_time_utc": departureTimeUtcIsoZ,
        "car_brand": carBrand,
        "plate": plate,
        "seats_total": seatsTotal,
      }),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Create ride failed: ${res.body}");
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> searchRides({
    required String token,
    required String campusFrom,
    required String sectorTo,
    required String targetTimeUtcIsoZ,
    required int windowMinutes,
  }) async {
    final url = Uri.parse("${ApiConfig.ridesBase}${ApiConfig.searchRidePath}").replace(
      queryParameters: {
        "campus_from": campusFrom,
        "sector_to": sectorTo,
        "target_time_utc": targetTimeUtcIsoZ,
        "window_minutes": windowMinutes.toString(),
      },
    );

    final res = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) {
      throw Exception("Search rides failed: ${res.body}");
    }

    final data = jsonDecode(res.body);

    // tu backend devuelve SearchResponse con "results"
    if (data is Map<String, dynamic> && data["results"] is List) {
      return data["results"] as List;
    }

    // fallback si algún día devuelves lista directa
    if (data is List) return data;

    return [];
  }
}
