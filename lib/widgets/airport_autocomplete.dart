import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_typeahead/flutter_typeahead.dart';

class AirportAutocomplete extends StatefulWidget {
  final Function(String code, String name) onSelected;
  final String? originCode;
  final bool isDestination;
  const AirportAutocomplete({
    super.key,
    required this.onSelected,
    this.originCode,
    this.isDestination = false,
  });

  @override
  State<AirportAutocomplete> createState() => _AirportAutocompleteState();
}

class _AirportAutocompleteState extends State<AirportAutocomplete> {
  final TextEditingController _controller = TextEditingController();
  Future<List<Map<String, String>>> fetchSuggestions(String query) async {
    if (widget.isDestination && widget.originCode != null) {
      final url = Uri.parse(
        'http://192.168.1.83:8080/api/search/flights?origin=${widget.originCode}&destination=$query',
      );
      try {
        final response = await http
            .get(url)
            .timeout(const Duration(seconds: 5));
        print('API response (destination): ${response.body}');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final flights = data['flights'] ?? [];
          final destinations = flights
              .where((f) => f['destinationCode'] != null)
              .map((f) => f['destinationCode'] as String)
              .toSet()
              .toList();
          final filtered = destinations
              .where((code) => code.toLowerCase().contains(query.toLowerCase()))
              .toList();
          if (filtered.isEmpty) {
            return [
              {'code': '', 'name': 'No airports found'},
            ];
          }
          return filtered.map((code) => {'code': code, 'name': code}).toList();
        }
      } catch (e) {
        print('Error fetching destination airports: $e');
      }
      return [
        {'code': '', 'name': 'Error loading airports'},
      ];
    } else {
      // Flying From: obtenir codis d'origen únics de l'API
      final url = Uri.parse('http://192.168.1.83:8080/api/search/flights');
      try {
        final response = await http
            .get(url)
            .timeout(const Duration(seconds: 5));
        print('API response (origin): ${response.body}');
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final flights = data['flights'] ?? [];
          final origins = flights
              .where((f) => f['originCode'] != null)
              .map((f) => f['originCode'] as String)
              .toSet()
              .toList();

          final filtered = origins
              .where((code) => code.toLowerCase().contains(query.toLowerCase()))
              .toList();

          if (filtered.isEmpty) {
            return [
              {'code': '', 'name': 'No airports found'},
            ];
          }
          return filtered.map((code) => {'code': code, 'name': code}).toList();
        }
      } catch (e) {
        print('Error fetching origin airports: $e');
      }
      return [
        {'code': '', 'name': 'Error loading airports'},
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return TypeAheadField<Map<String, String>>(
      builder: (context, controller, focusNode) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: widget.isDestination ? 'Flying To' : 'Flying From',
            prefixIcon: Icon(
              widget.isDestination ? Icons.flight_land : Icons.flight_takeoff,
            ),
            border: OutlineInputBorder(),
          ),
        );
      },
      suggestionsCallback: fetchSuggestions,
      itemBuilder: (context, suggestion) {
        return ListTile(
          title: Text(suggestion['name'] ?? ''),
          subtitle: Text(suggestion['code'] ?? ''),
        );
      },
      onSelected: (suggestion) {
        _controller.text = '${suggestion['name']} (${suggestion['code']})';
        widget.onSelected(suggestion['code']!, suggestion['name']!);
      },
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text('No airports found'),
      ),
    );
  }
}
