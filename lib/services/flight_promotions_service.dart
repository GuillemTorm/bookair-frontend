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
  final uri = Uri.parse('$_apiBaseUrl/search/flights');
  final params = <String, String>{};
  void addParam(String key, String? value) {
    if (value != null && value.trim().isNotEmpty) {
      params[key] = value.trim();
    }
  }

  addParam('q', query);
  addParam('origin', origin);
  addParam('destination', destination);
  String formatDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  if (departureFrom != null) {
    params['departureFrom'] = formatDate(departureFrom);
  }
  if (departureTo != null) {
    params['departureTo'] = formatDate(departureTo);
  }

  // Nova lògica: recull totes les pàgines
  List<FlightPromotion> allPromos = [];
  int page = 0;
  int totalPages = 1;
  const pageSize = 50;
  do {
    final pageParams = Map<String, String>.from(params);
    pageParams['page'] = page.toString();
    pageParams['size'] = pageSize.toString();
    final requestUri = uri.replace(queryParameters: pageParams);
    final response = await http.get(requestUri).timeout(Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('Server responded with ${response.statusCode}');
    }
    final decoded = jsonDecode(response.body);
    final payload = _extractListPayload(decoded);
    allPromos.addAll(
      payload.whereType<Map<String, dynamic>>().map(
        (json) => FlightPromotion.fromJson(json),
      ),
    );
    // Llegeix el totalPages de la resposta
    if (decoded is Map && decoded.containsKey('totalPages')) {
      totalPages = decoded['totalPages'] is int
          ? decoded['totalPages']
          : int.tryParse(decoded['totalPages'].toString()) ?? 1;
    }
    page++;
  } while (page < totalPages);
  print(
    'Total vols trobats a fetchFlightPromotions: [32m${allPromos.length}[0m',
  );
  return allPromos;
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

const String _defaultApiBase = 'http://192.168.112.107:8080/api';
