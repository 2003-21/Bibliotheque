import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class StatisticsService {
  final ApiService _api = ApiService();

  Future<Map<String, dynamic>> getStatistics() async {
    final response = await _api.get("/statistics/overview");
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {};
  }
}
