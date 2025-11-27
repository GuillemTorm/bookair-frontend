import 'dart:convert';
import 'dart:io' show Platform, SocketException, NetworkInterface;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class AuthService {
  // IMPORTANT: si el mbl es fisic heu de posar la vostre IP del ordinador
  // LIDIA: 192.168.1.83
  // GUILLEM:
  // SASA:
  // AINA:
  static const String? debugHost = 'http://192.168.1.83:8080/api';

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
        // Prova de connexió a cada base URL candidata
        print('[AuthService] trying login at $base/auth/login');
        final response = await http.post(
          Uri.parse('$base/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'password': password}),
        );
        print(
          '[AuthService] response ${response.statusCode} from $base/auth/login',
        );
        if (response.statusCode == 200) return jsonDecode(response.body);
      } on SocketException catch (e) {
        // Error de xarxa: sovint indica que el backend no és accessible
        print('[AuthService] SocketException for $base: $e');
        // network error — try next candidate
        continue;
      } catch (e) {
        // Altres errors (parse, etc.) — continuar amb la següent base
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
        // Prova de registrar l'usuari amb cada URL candidata fins a tenir èxit
        print('[AuthService] trying register at $base/users');
        final response = await http.post(
          Uri.parse('$base/users'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(userData),
        );
        print('[AuthService] response ${response.statusCode} from $base/users');
        if (response.statusCode == 201) return jsonDecode(response.body);
      } on SocketException catch (e) {
        // SocketException: el servidor no respon o no s'hi pot connectar
        print('[AuthService] SocketException for $base: $e');
        // try next candidate
        continue;
      } catch (e) {
        print('[AuthService] error for $base: $e');
        continue;
      }
    }
    return null;
  }
}
