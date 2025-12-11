import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/airport_search_service.dart';

class FlightSearchResultsPage extends StatefulWidget {
  final String? fromCode;
  final String? fromName;
  final String? toCode;
  final String? toName;
  final DateTime? departureDate;
  final int adults;
  final int children;
  final int infants;
  final String flightClass;

  const FlightSearchResultsPage({
    super.key,
    required this.fromCode,
    required this.fromName,
    required this.toCode,
    required this.toName,
    required this.departureDate,
    required this.adults,
    required this.children,
    required this.infants,
    required this.flightClass,
  });

  @override
  State<FlightSearchResultsPage> createState() =>
      _FlightSearchResultsPageState();
}

class _FlightSearchResultsPageState extends State<FlightSearchResultsPage> {
  List flights = [];
  bool loading = true;
  Map<String, String> _codeToCity = {};

  @override
  void initState() {
    super.initState();
    fetchFlights();
  }

  Future<void> fetchFlights() async {
    setState(() => loading = true);
    final params = {
      'origin': widget.fromCode,
      'destination': widget.toCode,
      if (widget.departureDate != null)
        'date': widget.departureDate!.toIso8601String().substring(0, 10),
      'page': '0',
      'size': '50', // més gran per menys peticions
    };
    List allFlights = [];
    int page = 0;
    int totalPages = 1;
    do {
      final pageParams = Map<String, String>.from(params);
      pageParams['page'] = page.toString();
      final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://192.168.112.107:8080/api';
      final cleanBase = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
      final uri = Uri.parse('$cleanBase/search/flights').replace(queryParameters: pageParams);
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List fs = data['flights'] ?? [];
        allFlights.addAll(fs);
        // Llegeix el totalPages de la resposta
        if (data.containsKey('totalPages')) {
          totalPages = data['totalPages'] is int
              ? data['totalPages']
              : int.tryParse(data['totalPages'].toString()) ?? 1;
        }
        page++;
      } else {
        break;
      }
    } while (page < totalPages);

    // Recull tots els codis únics d'origen i destí
    final Set<String> codes = {};
    for (final f in allFlights) {
      if (f['originCode'] != null) codes.add(f['originCode']);
      if (f['destinationCode'] != null) codes.add(f['destinationCode']);
    }
    // Fes les crides de ciutat en paral·lel amb AirportSearchService
    final Map<String, String> codeToCity = {};
    final futures = codes.map((code) async {
      try {
        final name = await AirportSearchService.getAirportNameByCode(code);
        if (name.isNotEmpty && name != code) {
          codeToCity[code] = name;
        }
      } catch (_) {}
    }).toList();
    await Future.wait(futures);

    setState(() {
      flights = allFlights;
      loading = false;
      _codeToCity = codeToCity;
    });
    print('Total vols trobats: [32m${flights.length}[0m');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Available Flights'),
        backgroundColor: Color(0xFF181A20),
      ),
      backgroundColor: Color(0xFF23262A),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.fromName ?? widget.fromCode} ⇆ ${widget.toName ?? widget.toCode}',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4),
            Text(
              widget.departureDate != null
                  ? '${widget.departureDate!.day}/${widget.departureDate!.month}/${widget.departureDate!.year}'
                  : '',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              '${widget.adults} Adult, ${widget.children} Child, ${widget.infants} Infant, ${widget.flightClass}',
              style: TextStyle(color: Colors.white54),
            ),
            SizedBox(height: 16),
            loading
                ? Center(child: CircularProgressIndicator())
                : flights.isEmpty
                ? Text(
                    'No flights found.',
                    style: TextStyle(color: Colors.white),
                  )
                : Expanded(
                    child: ListView.builder(
                      itemCount: flights.length,
                      itemBuilder: (context, idx) {
                        final f = flights[idx];
                        return FlightCard(flight: f, codeToCity: _codeToCity);
                      },
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class FlightCard extends StatelessWidget {
  final Map flight;
  final Map<String, String> codeToCity;
  const FlightCard({super.key, required this.flight, required this.codeToCity});

  @override
  Widget build(BuildContext context) {
    final originCity = codeToCity[flight['originCode']] != null
        ? ' (${codeToCity[flight['originCode']]})'
        : '';
    final destCity = codeToCity[flight['destinationCode']] != null
        ? ' (${codeToCity[flight['destinationCode']]})'
        : '';
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Color(0xFF181A20),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.18),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imatge de fons dummy
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.network(
              'https://source.unsplash.com/400x120/?airplane,travel',
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        flight['stops'] == 0
                            ? 'DIRECT'
                            : '${flight['stops']} STOPS',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.yellow[700],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '10% OFF',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  '${flight['originCode']}$originCity ⇆ ${flight['destinationCode']}$destCity',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${flight['departureTime']} - ${flight['arrivalTime']}',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    if (flight['airline'] != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${flight['airline']}',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    Spacer(),
                    Text('Start from', style: TextStyle(color: Colors.white54)),
                    SizedBox(width: 4),
                    Text(
                      '\$${flight['price'].toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.blue[200],
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
