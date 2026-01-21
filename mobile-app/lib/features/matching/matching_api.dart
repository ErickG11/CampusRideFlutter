import 'package:dio/dio.dart';
import '../../core/config/api_config.dart';
import '../../core/network/dio_client.dart';

class MatchingApi {
  final Dio _dio = DioClient.create(baseUrl: ApiConfig.matchingBase);

  Future<List<dynamic>> findMatches({
    required String token,
    required String origin,
    required String destination,
    required String departureTimeIso,
    required int windowMinutes,
  }) async {
    final response = await _dio.post(
      ApiConfig.matchingPath,
      data: {
        "origin": origin,
        "destination": destination,
        "departure_time": departureTimeIso, // ISO string
        "window_minutes": windowMinutes,
      },
      options: Options(
        headers: {"Authorization": "Bearer $token"},
      ),
    );

    // Puede venir como lista o como {"results":[...]}
    final data = response.data;
    if (data is List) return data;
    if (data is Map && data["results"] is List) return data["results"] as List;

    return [];
  }
}
