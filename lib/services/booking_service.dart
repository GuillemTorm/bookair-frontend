import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'flight_promotions_service.dart';
import '../utils/auth_service.dart';
import 'airport_search_service.dart';
import '../config/app_config.dart';

class BookingService {

  static Future<Map<String, dynamic>> createBooking({
    required FlightPromotion flight, // Changed to accept FlightPromotion object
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
      final authService = AuthService(); // Instantiate AuthService
      final token = await authService.getToken();
      var user = await authService.getUser();

      if (token == null || user == null) {
        throw Exception('No authentication token or user found. Please login.');
      }

      // Check if user profile is incomplete (missing ID) and fetch it if needed
      if (user['id'] == null) {
        print('User profile incomplete (missing ID), fetching from backend...');
        final response = await authService.getProtected('users/me');
        if (response != null && response.statusCode == 200) {
          final fullProfile = jsonDecode(response.body);
          print('Fetched full user profile: $fullProfile');
          user = fullProfile;
          await authService.saveUser(user!); // Save for future use
        } else {
          print('Failed to fetch user profile. Status: ${response?.statusCode}');
        }
      }

      // Use flight.flightNumber as expected by the backend
      final flightNumber = flight.flightNumber;
      if (flightNumber.isEmpty) {
        print('WARNING: Flight Number is empty: ${flight.flightNumber}');
      }

      final url = Uri.parse('${AppConfig.apiBaseUrl}/bookings');

      // Construct the simplified body required by the backend
      final body = {
        "flightNumber": flightNumber,
        "contactEmail": contactEmail ?? user['email'],
        "contactPhone": contactPhone ?? user['phone'],
        "passengers": passengers,
        "cabinBag": cabinBag,
        "checkedBag": checkedBag,
        "adults": adults,
        "children": children,
        "infants": infants
      };

      print('Creating booking with simplified body: ${jsonEncode(body)}');
      print('DEBUG: Sending to URL: $url');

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

      final url = Uri.parse('${AppConfig.apiBaseUrl}/bookings');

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

  static Future<Map<String, dynamic>> getBookingById(String id) async {
    try {
      final authService = AuthService();
      final token = await authService.getToken();

      if (token == null) {
        throw Exception('No authentication token found. Please login.');
      }

      final url = Uri.parse('${AppConfig.apiBaseUrl}/bookings/$id');

      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      print('DEBUG: Get Booking By ID response: ${response.body}');

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      } else {
        throw Exception('Failed to get booking details: ${response.statusCode}');
      }
    } catch (e) {
      print('Error getting booking details: $e');
      rethrow;
    }
  }
}
