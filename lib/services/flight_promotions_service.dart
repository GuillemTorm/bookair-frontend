import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class FlightPromotion {
  final String id;
  final String flightNumber;
  final String originCode;
  final String destinationCode;
  final String departureTime;
  final String arrivalTime;
  final double price;
  final String airline;
  final int stops;
  final String aircraftType;
  final String terminal;

  FlightPromotion({
    required this.id,
    required this.flightNumber,
    required this.originCode,
    required this.destinationCode,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.airline,
    required this.stops,
    required this.aircraftType,
    required this.terminal,
  });

  factory FlightPromotion.fromJson(Map<String, dynamic> json) {
    return FlightPromotion(
      id: (json['id'] ?? '').toString(),
      flightNumber: (json['flightNumber'] ?? '').toString(),
      originCode: (json['originCode'] ?? '').toString(),
      destinationCode: (json['destinationCode'] ?? '').toString(),
      departureTime: (json['departureTime'] ?? '').toString(),
      arrivalTime: (json['arrivalTime'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      airline: (json['airline'] ?? '').toString(),
      stops: (json['stops'] as num?)?.toInt() ?? 0,
      aircraftType: (json['aircraftType'] ?? '').toString(),
      terminal: (json['terminal'] ?? '').toString(),
    );
  }
}

Future<List<FlightPromotion>> fetchFlightPromotions() async {
  final response = await http
      .get(Uri.parse('${_apiBaseUrl}/search/flights'))
      .timeout(Duration(seconds: 10));
  if (response.statusCode != 200) {
    throw Exception('Server responded with ${response.statusCode}');
  }
  final decoded = jsonDecode(response.body);
  final payload = _extractListPayload(decoded);
  return payload
      .whereType<Map<String, dynamic>>()
      .map((json) => FlightPromotion.fromJson(json))
      .toList();
}

List<dynamic> _extractListPayload(dynamic decoded) {
  if (decoded is List) return decoded;
  if (decoded is Map<String, dynamic>) {
    final content = decoded['content'];
    if (content is List) return content;
    final flights = decoded['flights'];
    if (flights is List) return flights;
    final data = decoded['data'];
    if (data is List) return data;
    for (final value in decoded.values) {
      final extracted = _extractListPayload(value);
      if (extracted.isNotEmpty) return extracted;
    }
  }
  return [];
}

String get _apiBaseUrl {
  final envUrl = dotenv.env['API_BASE_URL']?.trim();
  if (envUrl != null && envUrl.isNotEmpty) {
    return envUrl.replaceFirst(RegExp(r'/+$'), '');
  }
  return _defaultApiBase;
}

const String _defaultApiBase = 'http://192.168.1.83:8080/api';
