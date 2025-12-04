import 'package:http/http.dart' as http;
import 'dart:convert';

class AirportSearchService {
  static const String baseUrl = 'http://192.168.1.83:8080/api/search';

  /// Search airports by name (returns a list of airport maps with code and name)
  static Future<List<Map<String, String>>> searchAirportsByName(
    String query,
  ) async {
    final url = Uri.parse('[baseUrl]/airports/by-name?name=$query');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final airports = data['airports'] ?? [];
        return airports
            .map<Map<String, String>>(
              (a) => {'code': a['code'] ?? '', 'name': a['name'] ?? ''},
            )
            .toList();
      }
    } catch (e) {
      print('Error searching airports by name: $e');
    }
    return [
      {'code': '', 'name': 'Error loading airports'},
    ];
  }

  /// Get airport name by code (returns the name or code if not found)
  static Future<String> getAirportNameByCode(String code) async {
    final url = Uri.parse('[baseUrl]/airports/by-code?code=$code');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['name'] ?? code;
      }
    } catch (e) {
      print('Error fetching airport name by code: $e');
    }
    return code;
  }
}
