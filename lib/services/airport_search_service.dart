import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AirportSearchService {
  static String get baseUrl {
    final envUrl = dotenv.env['API_BASE_URL']?.trim();
    final base = (envUrl != null && envUrl.isNotEmpty) 
        ? envUrl 
        : 'http://192.168.112.107:8080/api';
    return '$base/search';
  }

  /// Search airports by name using backend Elasticsearch
  /// The backend returns results ordered by Elasticsearch relevance score
  static Future<List<Map<String, String>>> searchAirportsByName(
    String query,
  ) async {
    print('DEBUG searchAirportsByName: query=$query');

    try {
      final List<Map<String, String>> allResults = [];
      final String queryLower = query.toLowerCase();

      // Single call to backend Elasticsearch - returns top 50 most relevant results
      final pageUrl = Uri.parse(
        '$baseUrl/airports?q=${Uri.encodeComponent(query)}&page=0&size=50',
      );

      final response = await http
          .get(pageUrl)
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['content'] ?? [];

        // First pass: look for exact city match
        for (final a in content) {
          final city = (a['city'] ?? '').toString().toLowerCase();
          if (city == queryLower) {
            allResults.add({
              'code': (a['code'] ?? '').toString(),
              'name': (a['name'] ?? '').toString(),
            });
          }
        }

        // Second pass: look for name containing query
        if (allResults.isEmpty) {
          for (final a in content) {
            final name = (a['name'] ?? '').toString().toLowerCase();
            if (name.contains(queryLower)) {
              allResults.add({
                'code': (a['code'] ?? '').toString(),
                'name': (a['name'] ?? '').toString(),
              });
            }
          }
        }

        // Third pass: look for code match
        if (allResults.isEmpty) {
          for (final a in content) {
            final code = (a['code'] ?? '').toString().toLowerCase();
            if (code.contains(queryLower)) {
              allResults.add({
                'code': (a['code'] ?? '').toString(),
                'name': (a['name'] ?? '').toString(),
              });
            }
          }
        }

        print('DEBUG searchAirportsByName: total results=${allResults.length}');
        return allResults.isNotEmpty
            ? allResults
            : [
                {'code': '', 'name': 'No airports found for "$query"'},
              ];
      } else {
        print('DEBUG: Error ${response.statusCode}');
        return [
          {'code': '', 'name': 'Error loading airports'},
        ];
      }
    } catch (e) {
      print('Error searching airports by name: $e');
      return [
        {'code': '', 'name': 'Error loading airports'},
      ];
    }
  }

  /// Get airport name by code (returns the city name if available)
  static Future<String> getAirportNameByCode(String code) async {
    final url = Uri.parse('$baseUrl/airports/by-code?code=$code');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Return city name if available, otherwise return airport name
        final city = data['city'];
        if (city != null && city.toString().isNotEmpty) {
          return city.toString();
        }
        return data['name'] ?? code;
      }
    } catch (e) {
      print('Error fetching airport name by code: $e');
    }
    return code;
  }
  /// Get full airport details by code
  static Future<Map<String, dynamic>?> getAirportDetails(String code) async {
    final url = Uri.parse('$baseUrl/airports/by-code?code=$code');
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('Error fetching airport details by code: $e');
    }
    return null;
  }
}
