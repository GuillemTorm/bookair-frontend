import 'dart:convert';
import 'dart:io' show Platform, SocketException, NetworkInterface;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class AuthService {
  // Example: GET protected resource with JWT
  Future<http.Response?> getProtected(String endpoint) async {
    final base = AppConfig.apiBaseUrl;
    final token = await getToken();
    if (token == null) return null;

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

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final base = AppConfig.apiBaseUrl;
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
              print(
                  '[AuthService] User profile fetched and saved: $userProfile');
            } else {
              print(
                  '[AuthService] Failed to fetch user profile: ${userResponse.statusCode}');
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
    } catch (e) {
      print('[AuthService] error for $base: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> register(Map<String, dynamic> userData) async {
    final base = AppConfig.apiBaseUrl;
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
    } catch (e) {
      print('[AuthService] error for $base: $e');
    }
    return null;
  }
  Future<Map<String, dynamic>?> updateUser(Map<String, dynamic> userData) async {
    final base = AppConfig.apiBaseUrl;
    final token = await getToken();
    if (token == null) return null;

    try {
      print('[AuthService] updating user profile at $base/users/me');
      final response = await http.patch(
        Uri.parse('$base/users/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(userData),
      );

      print('[AuthService] response ${response.statusCode} from $base/users/me');

      if (response.statusCode == 200) {
        final updatedUser = jsonDecode(response.body);
        await saveUser(updatedUser);
        return updatedUser;
      } else {
        print('[AuthService] Failed to update user: ${response.body}');
      }
    } catch (e) {
      print('[AuthService] error updating user: $e');
    }
    return null;
  }

  Future<Map<String, dynamic>?> updateEmail(String newEmail) async {
    final base = AppConfig.apiBaseUrl;
    final token = await getToken();
    if (token == null) return null;

    try {
      print('[AuthService] updating email at $base/users/me/email');
      final response = await http.put(
        Uri.parse('$base/users/me/email'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'email': newEmail}),
      );

      print('[AuthService] response ${response.statusCode} from $base/users/me/email');

      if (response.statusCode == 200) {
        final updatedUser = jsonDecode(response.body);
        await saveUser(updatedUser);
        return updatedUser;
      } else {
        print('[AuthService] Failed to update email: ${response.body}');
      }
    } catch (e) {
      print('[AuthService] error updating email: $e');
    }
    return null;
  }

  Future<bool> updatePassword(String newPassword) async {
    final base = AppConfig.apiBaseUrl;
    final token = await getToken();
    if (token == null) return false;

    try {
      print('[AuthService] updating password at $base/users/me/password');
      final response = await http.put(
        Uri.parse('$base/users/me/password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'password': newPassword}),
      );

      print('[AuthService] response ${response.statusCode} from $base/users/me/password');

      if (response.statusCode == 204) {
        return true;
      } else {
        print('[AuthService] Failed to update password: ${response.body}');
      }
    } catch (e) {
      print('[AuthService] error updating password: $e');
    }
    return false;
  }

  Future<bool> verifyPassword(String email, String password) async {
    final result = await login(email, password);
    return result != null;
  }
}
