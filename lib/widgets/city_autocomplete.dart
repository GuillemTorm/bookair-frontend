import 'package:flutter/material.dart';
import '../services/airport_search_service.dart';

class CityAutocomplete extends StatefulWidget {
  final String label;
  final Function(String city) onSelected;
  const CityAutocomplete({
    super.key,
    required this.label,
    required this.onSelected,
  });

  @override
  State<CityAutocomplete> createState() => _CityAutocompleteState();
}

class _CityAutocompleteState extends State<CityAutocomplete> {
  final TextEditingController _controller = TextEditingController();
  List<String> _suggestions = [];
  bool _loading = false;

  Future<void> _searchCities(String query) async {
    setState(() => _loading = true);
    final airports = await AirportSearchService.searchAirportsByName(query);
    final cities = airports
        .map((a) => a['name'] ?? '')
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    setState(() {
      _suggestions = cities;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        Autocomplete<String>(
          optionsBuilder: (TextEditingValue textEditingValue) async {
            if (textEditingValue.text.isEmpty)
              return const Iterable<String>.empty();
            await _searchCities(textEditingValue.text);
            return _suggestions;
          },
          onSelected: (city) {
            _controller.text = city;
            widget.onSelected(city);
          },
          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Enter city',
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
                prefixIcon: Icon(Icons.location_city, color: Colors.white70),
              ),
              onChanged: (value) {
                _searchCities(value);
              },
            );
          },
        ),
      ],
    );
  }
}
