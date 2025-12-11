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
    // Nova implementació: buscar aeroports per nom de ciutat
    final String apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://192.168.112.107:8080/api';
    final url = Uri.parse(
      '$apiBaseUrl/search/airports/by-name?name=$query',
    );
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 5));
      print('API response (city): ${response.body}');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final airports = data['airports'] ?? [];
        final filtered = airports
            .where(
              (a) =>
                  (a['name'] ?? '').toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
        if (filtered.isEmpty) {
          return [
            {'code': '', 'name': 'No cities found'},
          ];
        }
        return filtered
            .map<Map<String, String>>(
              (a) => {'code': a['code'] ?? '', 'name': a['name'] ?? ''},
            )
            .toList();
      }
    } catch (e) {
      print('Error fetching cities: $e');
    }
    return [
      {'code': '', 'name': 'Error loading cities'},
    ];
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
        return ListTile(title: Text(suggestion['name'] ?? ''));
      },
      onSelected: (suggestion) {
        _controller.text = suggestion['name'] ?? '';
        widget.onSelected(suggestion['code']!, suggestion['name']!);
      },
      emptyBuilder: (context) => Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text('No airports found'),
      ),
    );
  }
}
