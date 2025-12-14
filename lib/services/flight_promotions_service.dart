import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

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
    print('DEBUG Flight JSON: $json');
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

Future<List<FlightPromotion>> fetchFlightPromotions({
  String? query,
  String? origin,
  String? destination,
  DateTime? departureFrom,
  DateTime? departureTo,
}) async {
  final uri = Uri.parse('${AppConfig.apiBaseUrl}/search/flights');
  final params = <String, String>{};
  void addParam(String key, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      params[key] = value.trim();
    }
  }

  addParam('q', query);
  addParam('originCode', origin);
  addParam('destinationCode', destination);
  String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  if (departureFrom != null) {
    params['departureFrom'] = formatDate(departureFrom);
  }
  if (departureTo != null) {
    params['departureTo'] = formatDate(departureTo);
  }

  // Nova lògica: només recull la primera pàgina (o la que es demani)
  // Això fa la cerca molt més ràpida.
  final pageParams = Map<String, String>.from(params);
  pageParams['page'] = '0'; // Sempre primera pàgina per defecte
  pageParams['size'] = '50'; // 50 resultats
  
  final requestUri = uri.replace(queryParameters: pageParams);
  final response = await http.get(requestUri).timeout(Duration(seconds: 10));
  
  if (response.statusCode != 200) {
    throw Exception('Server responded with ${response.statusCode}');
  }
  
  final decoded = jsonDecode(response.body);
  final payload = _extractListPayload(decoded);
  
  final List<FlightPromotion> promos = payload.whereType<Map<String, dynamic>>().map(
    (json) => FlightPromotion.fromJson(json),
  ).toList();

  print(
    'Total vols trobats a fetchFlightPromotions (pàgina 0):  [32m${promos.length} [0m',
  );
  return promos;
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
