import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class RidesService {
  static Future<Map<String, dynamic>> createRide({
    required String token,
    required String campusFrom,
    required String sectorTo,
    required DateTime departureTimeUtc,
    required String carBrand,
    required String plate,
    required int seatsTotal,
  }) async {
    final url = Uri.parse("${ApiConfig.ridesBase}${ApiConfig.createRidePath}");

    final body = {
      "campus_from": campusFrom,
      "sector_to": sectorTo,
      "departure_time_utc": departureTimeUtc.toIso8601String(),
      "car_brand": carBrand,
      "plate": plate,
      "seats_total": seatsTotal,
    };

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(body),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Create ride failed: ${res.body}");
    }

    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getMyRides({required String token}) async {
    final url = Uri.parse("${ApiConfig.ridesBase}${ApiConfig.myRidesPath}");

    final res = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) {
      throw Exception("Get my rides failed: ${res.body}");
    }

    final data = jsonDecode(res.body);

    // ✅ Caso 1: backend devuelve {"results": [...]}
    if (data is Map && data["results"] is List) {
      return data["results"] as List;
    }

    // ✅ Caso 2: backend devuelve una lista directa [...]
    if (data is List) return data;

    // Si el JSON no tiene el formato esperado
    return [];
  }
}
