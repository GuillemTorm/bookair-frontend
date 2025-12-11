import 'dart:convert';
import 'dart:io' show Platform, SocketException, NetworkInterface;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Example: GET protected resource with JWT
  Future<http.Response?> getProtected(String endpoint) async {
    final candidates = await _candidateBaseUrls();
    final token = await getToken();
    if (token == null) return null;
    for (final base in candidates) {
      try {
        final response = await http.get(
          Uri.parse('$base/$endpoint'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
        if (response.statusCode == 200) return response;
      } catch (e) {
        print('[AuthService] error for $base/$endpoint: $e');
        continue;
      }
    }
    return null;
  }

  static const String userKey = 'user_data';
  static const String jwtKey = 'jwt_token';

  // Save JWT token to shared preferences
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(jwtKey, token);
  }

  // Save full user object to shared preferences
  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(userKey, jsonEncode(user));
  }

  // Retrieve full user object from shared preferences
  Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(userKey);
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }

  // Retrieve JWT token from shared preferences
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(jwtKey);
  }

  // Remove JWT token and user data from shared preferences
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(jwtKey);
    await prefs.remove(userKey);
  }

  // Get email from JWT token
  Future<String?> getUserEmail() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      // JWT format: header.payload.signature
      final parts = token.split('.');
      if (parts.length != 3) return null;

      // Decode payload (base64)
      final payload = parts[1];
      // Add padding if needed
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final Map<String, dynamic> data = jsonDecode(decoded);

      return data['sub'] as String?; // 'sub' contains the email
    } catch (e) {
      print('[AuthService] Error decoding JWT: $e');
      return null;
    }
  }

  // Ara la IP/URL del backend es llegeix de .env
  static String? get debugHost => dotenv.env['API_BASE_URL'];

  // Build a list of candidate base URLs to try when contacting the backend.
  // This helps when running on emulator, simulator, or a physical device.
  Future<List<String>> _candidateBaseUrls() async {
    final List<String> urls = [];

    if (debugHost != null && debugHost!.isNotEmpty) {
      urls.add(debugHost!);
      return urls;
    }

    // Default localhost
    urls.add('http://localhost:8080/api');
    // Fallback specific IP
    urls.add('http://192.168.112.107:8080/api');

    // If running on Android emulator, add emulator host mapping first
    try {
      if (!kIsWeb && Platform.isAndroid) {
        urls.insert(0, 'http://10.0.2.2:8080/api');
      }
    } catch (_) {}

    // Try enumerating local network interfaces to include host IPs
    try {
      final interfaces = await NetworkInterface.list();
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          // IPv4 addresses have rawAddress length 4; skip loopback
          // Si trobem una IP IPv4 no-loopback, afegim la URL candidata
          if (addr.rawAddress.length == 4 && !addr.isLoopback) {
            final candidate = 'http://${addr.address}:8080/api';
            if (!urls.contains(candidate)) urls.add(candidate);
          }
        }
      }
    } catch (_) {
      // ignore failures enumerating interfaces
    }

    return urls;
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final candidates = await _candidateBaseUrls();
    for (final base in candidates) {
      try {
        print('[AuthService] trying login at $base/auth/login');
        final response = await http.post(
          Uri.parse('$base/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        );
        print(
          '[AuthService] response ${response.statusCode} from $base/auth/login',
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          print('[AuthService] Login response data: $data');
          final jwt = data['token'] ?? data['accessToken'];
          print('[AuthService] Extracted JWT: $jwt');
          if (jwt != null) {
            await saveToken(jwt);
            
            // Fetch full user profile
            try {
              final userResponse = await http.get(
                Uri.parse('$base/users/me'),
                headers: {
                  'Authorization': 'Bearer $jwt',
                  'Content-Type': 'application/json',
                },
              );
              if (userResponse.statusCode == 200) {
                final userProfile = jsonDecode(userResponse.body);
                await saveUser(userProfile);
                print('[AuthService] User profile fetched and saved: $userProfile');
                // Return the profile combined with token info if needed, or just the profile
                // But the app might expect the login response structure. 
                // Let's return the login response but ensure user data is saved.
              } else {
                print('[AuthService] Failed to fetch user profile: ${userResponse.statusCode}');
              }
            } catch (e) {
              print('[AuthService] Error fetching user profile: $e');
            }
          } else {
            print('[AuthService] WARNING: No token found in response!');
          }
          return data;
        }
      } on SocketException catch (e) {
        print('[AuthService] SocketException for $base: $e');
        continue;
      } catch (e) {
        print('[AuthService] error for $base: $e');
        continue;
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> register(Map<String, dynamic> userData) async {
    final candidates = await _candidateBaseUrls();
    for (final base in candidates) {
      try {
        print('[AuthService] trying register at $base/auth/register');
        final response = await http.post(
          Uri.parse('$base/auth/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(userData),
        );
        print(
          '[AuthService] response ${response.statusCode} from $base/auth/register',
        );
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final jwt = data['token'] ?? data['accessToken'];
          if (jwt != null) {
            await saveToken(jwt);
            await saveUser(data);
          }
          return data;
        }
      } on SocketException catch (e) {
        print('[AuthService] SocketException for $base: $e');
        continue;
      } catch (e) {
        print('[AuthService] error for $base: $e');
        continue;
      }
    }
    return null;
  }
}
