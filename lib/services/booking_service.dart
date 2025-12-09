import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BookingService {
  static String get _apiBaseUrl {
    const envUrl = String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://192.168.1.83:8080',
    );
    return envUrl.replaceFirst(RegExp(r'/+$'), '');
  }

  static Future<Map<String, dynamic>> createBooking({
    required String flightNumber,
    required int adults,
    required int children,
    required int infants,
    required int cabinBag,
    required int checkedBag,
    required List<Map<String, dynamic>> passengers,
    String? contactEmail,
    String? contactPhone,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      if (token == null) {
        throw Exception('No authentication token found. Please login.');
      }

      final url = Uri.parse('$_apiBaseUrl/api/bookings');

      final body = {
        'flightNumber': flightNumber,
        'adults': adults,
        'children': children,
        'infants': infants,
        'cabinBag': cabinBag,
        'checkedBag': checkedBag,
        'passengers': passengers,
        if (contactEmail != null) 'contactEmail': contactEmail,
        if (contactPhone != null) 'contactPhone': contactPhone,
      };

      print('Creating booking: ${jsonEncode(body)}');
      print('DEBUG: Sending to URL: $url');
      print('DEBUG: Token (first 20 chars): ${token.substring(0, 20)}...');
      print('DEBUG: Full token: $token');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response headers: ${response.headers}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else if (response.statusCode == 403) {
        throw Exception(
          'Forbidden: You do not have permission to create bookings. Response: ${response.body}',
        );
      } else {
        throw Exception(
          'Failed to create booking: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error creating booking: $e');
      rethrow;
    }
  }

  static Future<List<dynamic>> getUserBookings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwt_token');

      print('DEBUG: Token value: $token');
      print('DEBUG: All keys in SharedPreferences: ${prefs.getKeys()}');

      if (token == null) {
        throw Exception('No authentication token found. Please login.');
      }

      final url = Uri.parse('$_apiBaseUrl/api/bookings');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      print('DEBUG: Response status: ${response.statusCode}');
      print('DEBUG: Response body: ${response.body}');

      if (response.statusCode == 200) {
        final bookings = jsonDecode(response.body);
        print('DEBUG: Bookings data: $bookings');
        return bookings;
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw Exception('Failed to get bookings: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting bookings: $e');
      rethrow;
    }
  }
}
