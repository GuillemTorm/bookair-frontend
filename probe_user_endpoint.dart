import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> main() async {
  final token = 'eyJhbGciOiJIUzM4NCJ9.eyJzdWIiOiJqb2Fuc0BleGFtcGxlLmNvbSIsImlhdCI6MTc2NTQ2NDgwMSwiZXhwIjoxNzY1NTUxMjAxfQ.YDhne_ra-xHIz7lu_EEaohjwqdNlmwQH97YonvY_mO0UDfbdS-IhRC0J68oq4BjQ';
  final baseUrl = 'http://192.168.112.107:8080/api';
  final headers = {
    'Authorization': 'Bearer $token',
    'Content-Type': 'application/json',
  };

  final endpoints = [
    '/users/me',
    '/auth/me',
    '/users/profile',
    '/users/search/findByEmail?email=joans@example.com',
    '/users?email=joans@example.com',
  ];

  for (final endpoint in endpoints) {
    final url = Uri.parse('$baseUrl$endpoint');
    print('Testing $url...');
    try {
      final response = await http.get(url, headers: headers);
      print('Status: ${response.statusCode}');
      if (response.statusCode == 200) {
        print('Body: ${response.body}');
        print('SUCCESS! Found endpoint: $endpoint');
        return;
      }
    } catch (e) {
      print('Error: $e');
    }
    print('---');
  }
  print('No endpoint found.');
}
