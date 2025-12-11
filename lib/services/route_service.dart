import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class RouteService {
  static String get _apiBaseUrl {
    final envUrl = dotenv.env['API_BASE_URL']?.trim();
    if (envUrl != null && envUrl.isNotEmpty) {
      // Remove trailing slashes and /api suffix if present
      String url = envUrl.replaceFirst(RegExp(r'/+$'), '');
      if (url.endsWith('/api')) {
        url = url.substring(0, url.length - 4);
      }
      return url;
    }
    return 'http://192.168.112.107:8080';
  }

  /// Cerca aeroports origen per text (amb Elasticsearch)
  static Future<List<String>> searchOrigins(
    String searchText, {
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse(
        '$_apiBaseUrl/api/routes/search/origins?q=$searchText&limit=$limit',
      );
      print('DEBUG: Searching origins: $url');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        print('DEBUG: Found ${data.length} origins matching "$searchText"');

        return data
            .map((item) {
              String code = (item['code'] ?? '').toString();
              String city = (item['city'] ?? code).toString();
              return '$city ($code)'; // "Barcelona (BCN)"
            })
            .where((text) => text.isNotEmpty)
            .toList();
      } else {
        print('ERROR searching origins: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching origins: $e');
      return [];
    }
  }

  /// Cerca destinacions per origen i text opcional (amb Elasticsearch)
  static Future<List<String>> searchDestinations(
    String originCode,
    String searchText, {
    int limit = 20,
  }) async {
    if (originCode.isEmpty) return [];

    try {
      final url = Uri.parse(
        '$_apiBaseUrl/api/routes/search/destinations?origin=$originCode&q=$searchText&limit=$limit',
      );
      print('DEBUG: Searching destinations: $url');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        print(
          'DEBUG: Found ${data.length} destinations matching "$searchText"',
        );

        return data
            .map((item) {
              String code = (item['code'] ?? '').toString();
              String city = (item['city'] ?? code).toString();
              return '$city ($code)'; // "Madrid (MAD)"
            })
            .where((text) => text.isNotEmpty)
            .toList();
      } else {
        print('ERROR searching destinations: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching destinations: $e');
      return [];
    }
  }
}
