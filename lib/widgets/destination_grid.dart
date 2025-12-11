import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../services/airport_search_service.dart';
import '../config/app_config.dart';

import '../screens/destination_flights_screen.dart';

// `DestinationGrid` mostra 8 ciutats aleatòries extretes de l'API de vols.
class DestinationGrid extends StatefulWidget {
  const DestinationGrid({Key? key}) : super(key: key);

  @override
  State<DestinationGrid> createState() => _DestinationGridState();
}

class _DestinationGridState extends State<DestinationGrid> {
  List<String> _cityCodes = [];
  Map<String, String> _codeToCity = {};
  bool _loading = true;
  String? _error;

  // Mapping de codi a foto real (Unsplash, Wikimedia, etc.)
  static const Map<String, String> codeToPhoto = {
    'BCN':
        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80', // Barcelona
    'MAD':
        'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80', // Madrid
    'CDG':
        'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&fit=crop&w=400&q=80', // París
    'LHR':
        'https://images.unsplash.com/photo-1467269204594-9661b134dd2b?auto=format&fit=crop&w=400&q=80', // Londres
    'FCO':
        'https://images.unsplash.com/photo-1504198453319-5ce911bafcde?auto=format&fit=crop&w=400&q=80', // Roma (Coliseu)
    'JFK':
        'https://images.unsplash.com/photo-1549921296-3a4b61b2c8e8?auto=format&fit=crop&w=400&q=80', // Nova York
    'LAX':
        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=400&q=80', // Los Angeles
    'AMS':
        'https://images.unsplash.com/photo-1465414829459-d228b58caf6e?auto=format&fit=crop&w=400&q=80', // Amsterdam
    'FRA':
        'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?auto=format&fit=crop&w=400&q=80', // Frankfurt
    'IST':
        'https://images.unsplash.com/photo-1465101046530-73398c7f28ca?auto=format&fit=crop&w=400&q=80', // Istanbul
    'DXB':
        'https://images.unsplash.com/photo-1506377247377-2a5b3b417ebb?auto=format&fit=crop&w=400&q=80', // Dubai
    'HND':
        'https://images.unsplash.com/photo-1465101178521-c1a4c8a0a8b7?auto=format&fit=crop&w=400&q=80', // Tòquio
    'GRU':
        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80', // São Paulo
    'SYD':
        'https://images.unsplash.com/photo-1506744038136-46273834b3fb?auto=format&fit=crop&w=400&q=80', // Sydney
    'YYZ':
        'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80', // Toronto
    'SFO':
        'https://images.unsplash.com/photo-1500534314209-a25ddb2bd429?auto=format&fit=crop&w=400&q=80', // San Francisco
    'LIS':
        'https://images.unsplash.com/photo-1464983953574-0892a716854b?auto=format&fit=crop&w=400&q=80', // Lisboa
    'DUB':
        'https://images.unsplash.com/photo-1467269204594-9661b134dd2b?auto=format&fit=crop&w=400&q=80', // Dublín
    // ...afegeix més codis si vols
  };

  @override
  void initState() {
    super.initState();
    _fetchCities();
  }

  Future<void> _fetchCities() async {
    try {
      final apiBase = AppConfig.apiBaseUrl;
      // 1. Get all flights
      final flightsResp = await http.get(Uri.parse('$apiBase/search/flights'));
      if (flightsResp.statusCode != 200) throw Exception('Flights error');
      final Map<String, dynamic> flightsData = jsonDecode(flightsResp.body);
      final List flights = flightsData['flights'] ?? [];
      final Set<String> codes = {};
      for (final flight in flights) {
        if (flight['originCode'] != null) codes.add(flight['originCode']);
        if (flight['destinationCode'] != null)
          codes.add(flight['destinationCode']);
      }
      final List<String> allCodes = codes.toList();
      allCodes.shuffle(Random());

      // 2. Get airport info for those codes (using AirportSearchService)
      final Map<String, String> codeToCity = {};
      for (final code in allCodes) {
        try {
          final cityName = await AirportSearchService.getAirportNameByCode(
            code,
          );
          if (cityName.isNotEmpty && cityName != code) {
            codeToCity[code] = cityName;
          }
        } catch (_) {
          // Si falla una crida, simplement no afegeixem la ciutat
        }
      }
      setState(() {
        _cityCodes = allCodes.take(8).toList();
        _codeToCity = codeToCity;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _cityCodes = [];
        _codeToCity = {};
        _loading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Error: $_error'));
    }
    if (_cityCodes.isEmpty) {
      return Center(
        child: Text(
          'No s’han trobat ciutats',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }
    return GridView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.85,
      ),
      itemCount: _cityCodes.length,
      itemBuilder: (context, index) {
        final code = _cityCodes[index];
        final name =
            (_codeToCity[code] != null && _codeToCity[code]!.isNotEmpty)
            ? _codeToCity[code]!
            : '[$code]';
        final photoUrl =
            codeToPhoto[code] ??
            'https://picsum.photos/seed/${code.hashCode}/200/200';
        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    DestinationFlightsScreen(cityCode: code, cityName: name),
              ),
            );
          },
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(photoUrl),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 6),
              Text(name, style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
        );
      },
    );
  }
}
