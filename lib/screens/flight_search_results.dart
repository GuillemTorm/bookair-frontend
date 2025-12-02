import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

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
    };
    final uri = Uri.http('192.168.1.83:8080', '/api/search/flights', params);
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        flights = data['flights'] ?? [];
        loading = false;
      });
    } else {
      setState(() {
        flights = [];
        loading = false;
      });
    }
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
                        return FlightCard(flight: f);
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
  const FlightCard({super.key, required this.flight});

  @override
  Widget build(BuildContext context) {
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
                  '${flight['originCode']} ⇆ ${flight['destinationCode']}',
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
