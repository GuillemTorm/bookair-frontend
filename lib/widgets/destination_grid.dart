import 'package:flutter/material.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'dart:math';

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

  // Llista curada de ciutats populars
  static const List<Map<String, String>> _popularCities = [
    {'code': 'LHR', 'name': 'London'},
    {'code': 'CDG', 'name': 'Paris'},
    {'code': 'JFK', 'name': 'New York'},
    {'code': 'HND', 'name': 'Tokyo'},
    {'code': 'DXB', 'name': 'Dubai'},
    {'code': 'SIN', 'name': 'Singapore'},
    {'code': 'BCN', 'name': 'Barcelona'},
    {'code': 'MAD', 'name': 'Madrid'},
    {'code': 'FCO', 'name': 'Rome'},
    {'code': 'BER', 'name': 'Berlin'},
    {'code': 'AMS', 'name': 'Amsterdam'},
    {'code': 'SYD', 'name': 'Sydney'},
    {'code': 'LAX', 'name': 'Los Angeles'},
    {'code': 'SFO', 'name': 'San Francisco'},
    {'code': 'YYZ', 'name': 'Toronto'},
    {'code': 'BKK', 'name': 'Bangkok'},
    {'code': 'IST', 'name': 'Istanbul'},
    {'code': 'BOM', 'name': 'Mumbai'},
    {'code': 'DEL', 'name': 'Delhi'},
    {'code': 'GRU', 'name': 'São Paulo'},
    {'code': 'MEX', 'name': 'Mexico City'},
    {'code': 'CAI', 'name': 'Cairo'},
    {'code': 'CPT', 'name': 'Cape Town'},
    {'code': 'ICN', 'name': 'Seoul'},
    {'code': 'MIA', 'name': 'Miami'},
    {'code': 'LAS', 'name': 'Las Vegas'},
    {'code': 'RIO', 'name': 'Rio de Janeiro'},
    {'code': 'ATH', 'name': 'Athens'},
    {'code': 'VIE', 'name': 'Vienna'},
  ];

  // Mapping de codi a foto real (Unsplash)
  static const Map<String, String> codeToPhoto = {
    'LHR': 'https://images.unsplash.com/photo-1513635269975-59663e0ac1ad?auto=format&fit=crop&w=400&q=80', // London
    'CDG': 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?auto=format&fit=crop&w=400&q=80', // Paris
    'JFK': 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?auto=format&fit=crop&w=400&q=80', // New York
    'HND': 'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?auto=format&fit=crop&w=400&q=80', // Tokyo
    'DXB': 'https://images.unsplash.com/photo-1512453979798-5ea266f8880c?auto=format&fit=crop&w=400&q=80', // Dubai
    'SIN': 'https://images.unsplash.com/photo-1525625293386-3f8f99389edd?auto=format&fit=crop&w=400&q=80', // Singapore
    'BCN': 'https://images.unsplash.com/photo-1583422409516-2895a77efded?auto=format&fit=crop&w=400&q=80', // Barcelona
    'MAD': 'https://images.unsplash.com/photo-1539037116277-4db20889f2d4?auto=format&fit=crop&w=400&q=80', // Madrid
    'FCO': 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?auto=format&fit=crop&w=400&q=80', // Rome
    'BER': 'https://images.unsplash.com/photo-1560969184-10fe8719e047?auto=format&fit=crop&w=400&q=80', // Berlin
    'AMS': 'https://images.unsplash.com/photo-1534351590666-13e3e96b5017?auto=format&fit=crop&w=400&q=80', // Amsterdam
    'SYD': 'https://images.unsplash.com/photo-1506973035872-a4ec16b8e8d9?auto=format&fit=crop&w=400&q=80', // Sydney
    'LAX': 'https://images.unsplash.com/photo-1580655653885-65763b2597d0?auto=format&fit=crop&w=400&q=80', // Los Angeles
    'SFO': 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?auto=format&fit=crop&w=400&q=80', // San Francisco
    'YYZ': 'https://images.unsplash.com/photo-1517935706615-2717063c2225?auto=format&fit=crop&w=400&q=80', // Toronto
    'BKK': 'https://images.unsplash.com/photo-1508009603885-50cf7c579365?auto=format&fit=crop&w=400&q=80', // Bangkok
    'IST': 'https://images.unsplash.com/photo-1524231757912-21f4fe3a7200?auto=format&fit=crop&w=400&q=80', // Istanbul
    'BOM': 'https://images.unsplash.com/photo-1529253355930-ddbe423a2ac7?auto=format&fit=crop&w=400&q=80', // Mumbai
    'DEL': 'https://images.unsplash.com/photo-1587595431973-160d0d94add1?auto=format&fit=crop&w=400&q=80', // Delhi
    'GRU': 'https://images.unsplash.com/photo-1543059080-f9b1272213d5?auto=format&fit=crop&w=400&q=80', // Sao Paulo
    'MEX': 'https://images.unsplash.com/photo-1518105779142-d975f22f1b0a?auto=format&fit=crop&w=400&q=80', // Mexico City
    'CAI': 'https://images.unsplash.com/photo-1572252009286-268acec5ca0a?auto=format&fit=crop&w=400&q=80', // Cairo
    'CPT': 'https://images.unsplash.com/photo-1580060839134-75a5edca2e99?auto=format&fit=crop&w=400&q=80', // Cape Town
    'ICN': 'https://images.unsplash.com/photo-1538485399081-7191377e8241?auto=format&fit=crop&w=400&q=80', // Seoul
    'MIA': 'https://images.unsplash.com/photo-1514214246283-d427a95c5d2f?auto=format&fit=crop&w=400&q=80', // Miami
    'LAS': 'https://images.unsplash.com/photo-1605833556294-ea5c7a74f57d?auto=format&fit=crop&w=400&q=80', // Las Vegas
    'RIO': 'https://images.unsplash.com/photo-1483729558449-99ef09a8c325?auto=format&fit=crop&w=400&q=80', // Rio
    'ATH': 'https://images.unsplash.com/photo-1603565816030-6b389eeb23cb?auto=format&fit=crop&w=400&q=80', // Athens
    'VIE': 'https://images.unsplash.com/photo-1516550893923-42d28e5677af?auto=format&fit=crop&w=400&q=80', // Vienna
  };

  @override
  void initState() {
    super.initState();
    _loadRandomCities();
  }

  void _loadRandomCities() {
    // 1. Barrejar la llista completa
    final List<Map<String, String>> allCities = List.from(_popularCities);
    allCities.shuffle(Random());

    // 2. Agafar les primeres 8
    final selectedCities = allCities.take(8).toList();

    // 3. Actualitzar l'estat
    setState(() {
      _cityCodes = selectedCities.map((c) => c['code']!).toList();
      _codeToCity = {for (var c in selectedCities) c['code']!: c['name']!};
      _loading = false;
      _error = null;
    });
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
                      onError: (exception, stackTrace) {
                        // Fallback logic handled by errorBuilder if we were using Image.network,
                        // but for DecorationImage it's harder.
                        // Let's switch to using a Child Image instead of DecorationImage for better error handling.
                      },
                    ),
                  ),
                  child: Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey[800],
                        child: Icon(Icons.image_not_supported, color: Colors.white54),
                      );
                    },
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
