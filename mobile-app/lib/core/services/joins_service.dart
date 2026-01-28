import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class JoinsService {
  static Future<void> joinRide({
    required String token,
    required int rideId,
  }) async {
    final url = Uri.parse("${ApiConfig.joinsBase}${ApiConfig.joinPath}");

    final res = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode({"ride_id": rideId}),
    );

    if (res.statusCode != 200 && res.statusCode != 201) {
      throw Exception("Join failed: ${res.body}");
    }
  }
}
