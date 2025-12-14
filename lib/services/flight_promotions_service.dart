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

  // Nova lògica: "Brute Force" si hi ha filtre de dates
  // Si busquem una data concreta, escanegem múltiples pàgines perquè el backend no filtra bé
  int maxPages = 1;
  int pageSize = 50;
  
  if (departureFrom != null || departureTo != null) {
    maxPages = 20; // Escanejar fins a 20 pàgines (1000 vols)
    pageSize = 50;
  }

  final List<FlightPromotion> allPromos = [];

  for (int page = 0; page < maxPages; page++) {
    try {
      final pageParams = Map<String, String>.from(params);
      pageParams['page'] = page.toString();
      pageParams['size'] = pageSize.toString();
      
      final requestUri = uri.replace(queryParameters: pageParams);
      print('DEBUG: Fetching page $page for date search... $requestUri');
      
      final response = await http.get(requestUri).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final payload = _extractListPayload(decoded);
        
        final List<FlightPromotion> pagePromos = payload.whereType<Map<String, dynamic>>().map(
          (json) => FlightPromotion.fromJson(json),
        ).toList();

        if (pagePromos.isEmpty) break; // No hi ha més resultats

        allPromos.addAll(pagePromos);

        // Si ja tenim prou resultats vàlids, parem
        // Filtrar els d'aquesta pàgina per veure quants en tenim de bons
        final currentValid = _filterPromotions(
          pagePromos, 
          origin, 
          destination, 
          departureFrom, 
          departureTo
        );
        
        // Si tenim almenys 5 resultats vàlids en total (acumulats), parem
        // Però necessitem comptar els acumulats reals
        final totalValid = _filterPromotions(
          allPromos, 
          origin, 
          destination, 
          departureFrom, 
          departureTo
        );

        if (totalValid.length >= 10) {
          print('DEBUG: Found enough valid flights (${totalValid.length}), stopping scan.');
          break;
        }
      } else {
        break;
      }
    } catch (e) {
      print('Error fetching page $page: $e');
      break;
    }
  }

  print(
    'Total vols escanejats:  [32m${allPromos.length} [0m',
  );

  // Client-side filtering to ensure strict matching
  final filteredPromos = _filterPromotions(
    allPromos, 
    origin, 
    destination, 
    departureFrom, 
    departureTo
  );

  print(
    'Vols després del filtratge estricte:  [32m${filteredPromos.length} [0m',
  );

  return filteredPromos;
}

List<FlightPromotion> _filterPromotions(
  List<FlightPromotion> promos,
  String? origin,
  String? destination,
  DateTime? departureFrom,
  DateTime? departureTo,
) {
  return promos.where((flight) {
    bool matchesOrigin = true;
    bool matchesDestination = true;

    if (origin != null && origin.isNotEmpty) {
      matchesOrigin = flight.originCode == origin;
    }

    if (destination != null && destination.isNotEmpty) {
      matchesDestination = flight.destinationCode == destination;
    }

    bool matchesDate = true;
    try {
      final flightDate = DateTime.parse(flight.departureTime);
      
      if (departureFrom != null) {
        // Compare dates ignoring time
        final from = DateTime(departureFrom.year, departureFrom.month, departureFrom.day);
        final flight = DateTime(flightDate.year, flightDate.month, flightDate.day);
        if (flight.isBefore(from)) {
          matchesDate = false;
        }
      }

      if (departureTo != null && matchesDate) {
        // Compare dates ignoring time
        final to = DateTime(departureTo.year, departureTo.month, departureTo.day);
        final flight = DateTime(flightDate.year, flightDate.month, flightDate.day);
        if (flight.isAfter(to)) {
          matchesDate = false;
        }
      }
    } catch (e) {
      matchesDate = false; 
    }

    return matchesOrigin && matchesDestination && matchesDate;
  }).toList();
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
