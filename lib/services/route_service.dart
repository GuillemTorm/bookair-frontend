import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../config/app_config.dart';

class RouteService {

  /// Cerca aeroports origen per text (amb Elasticsearch)
  static Future<List<String>> searchOrigins(
    String searchText, {
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse(
        '${AppConfig.apiBaseUrl}/routes/search/origins?q=$searchText&limit=$limit',
      );
      print('DEBUG: Searching origins: $url');
      final response = await http.get(url).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List;
        print('DEBUG: Found ${data.length} origins matching "$searchText"');

        return data
            .map((item) {
              String code = (item['code'] ?? '').toString();
              String city = (item['city'] ?? code).toString();
              return '$city ($code)'; // "Barcelona (BCN)"
            })
            .where((text) => text.isNotEmpty)
            .toList();
      } else {
        print('ERROR searching origins: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error searching origins: $e');
      return [];
    }
  }

  /// Cerca destinacions per origen i text opcional (Optimitzat amb Elasticsearch)
  static Future<List<String>> searchDestinations(
    String originCode,
    String searchText, {
    int limit = 20,
  }) async {
    if (originCode.isEmpty) return [];

    try {
      // CAS 1: Cerca buida -> Retornar destinacions populars des de l'origen
      if (searchText.isEmpty) {
        // Fem servir /search/flights per trobar vols des de l'origen
        // Això ens donarà les destinacions disponibles
        final url = Uri.parse(
          '${AppConfig.apiBaseUrl}/search/flights?originCode=$originCode&page=0&size=50',
        );
        print('DEBUG: Fetching flights for empty search: $url');
        final response = await http.get(url).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final content = data['content'] as List? ?? [];
          
          // Extraiem destinacions úniques
          final uniqueDestinations = <String>{};
          for (final flight in content) {
            final dest = flight['destinationCode'];
            if (dest != null) {
              uniqueDestinations.add(dest.toString());
            }
          }

          // Obtenim els noms de les ciutats en paral·lel
          final List<String> results = [];
          for (final code in uniqueDestinations.take(limit)) {
             // TODO: Idealment això hauria de ser una crida batch, però per ara fem una per una
             // Com que són poques (limit), no hauria de ser greu.
             // Podem optimitzar-ho fent servir AirportSearchService si cal.
             // Per simplicitat, fem servir una funció helper aquí o importem el servei.
             // Assumim que AirportSearchService ja té un mètode per obtenir nom per codi.
             // Per evitar dependències circulars o complexes, farem una crida simple aquí o importarem.
             // Com que no puc importar fàcilment sense veure els imports, faré servir una crida directa.
             final name = await _getCityName(code);
             results.add('$name ($code)');
          }
          return results;
        }
      } 
      
      // CAS 2: Cerca amb text -> Buscar aeroports i verificar connectivitat
      else {
        // 1. Buscar aeroports que coincideixin amb el text
        final airportsUrl = Uri.parse(
          '${AppConfig.apiBaseUrl}/search/airports?q=${Uri.encodeComponent(searchText)}&page=0&size=20',
        );
        final airportsResponse = await http.get(airportsUrl).timeout(const Duration(seconds: 5));
        
        if (airportsResponse.statusCode == 200) {
          final airportsData = json.decode(airportsResponse.body);
          final airportsContent = airportsData['content'] as List? ?? [];
          
          final List<String> validDestinations = [];
          
          // 2. Per a cada aeroport trobat, verificar si hi ha vols des de l'origen
          // Això es fa en paral·lel per velocitat
          await Future.wait(airportsContent.map((airport) async {
            final destCode = airport['code'];
            final destName = airport['city'] ?? airport['name'];
            
            if (destCode == originCode) return; // No volem vols a l'origen

            // Verifiquem si hi ha almenys 1 vol
            final flightCheckUrl = Uri.parse(
              '${AppConfig.apiBaseUrl}/search/flights?originCode=$originCode&destinationCode=$destCode&page=0&size=1',
            );
            
            try {
              final flightResponse = await http.get(flightCheckUrl).timeout(const Duration(seconds: 2));
              if (flightResponse.statusCode == 200) {
                final flightData = json.decode(flightResponse.body);
                final totalElements = flightData['totalElements'] as int? ?? 0;
                
                if (totalElements > 0) {
                  validDestinations.add('$destName ($destCode)');
                }
              }
            } catch (e) {
              // Ignorem errors de connectivitat puntuals en la verificació
            }
          }));
          
          return validDestinations.take(limit).toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error searching destinations: $e');
      return [];
    }
  }

  static Future<String> _getCityName(String code) async {
    try {
      final url = Uri.parse('${AppConfig.apiBaseUrl}/search/airports/by-code?code=$code');
      final response = await http.get(url).timeout(const Duration(seconds: 2));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['city'] ?? data['name'] ?? code;
      }
    } catch (_) {}
    return code;
  }
}
