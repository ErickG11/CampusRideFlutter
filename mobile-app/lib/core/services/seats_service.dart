import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class SeatsService {
  static Future<int> getAvailableSeats({
    required String token,
    required int rideId,
  }) async {
    final url = Uri.parse("${ApiConfig.seatsBase}${ApiConfig.seatsAvailabilityPath(rideId)}");

    final res = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode != 200) {
      throw Exception("Seats availability failed: ${res.body}");
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;

    // ✅ tu backend devuelve: seats_left
    final seatsLeft = data["seats_left"];
    if (seatsLeft == null) return 0;

    return (seatsLeft as num).toInt();
  }
}
