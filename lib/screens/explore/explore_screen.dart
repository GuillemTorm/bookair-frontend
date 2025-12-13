import 'dart:async';

import 'package:flutter/material.dart';
import '../../services/flight_promotions_service.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/flight_promotion_card.dart';
import '../flight_details_screen.dart';
import '../../services/airport_search_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _currentIndex = 1;

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _originController = TextEditingController();
  List<FlightPromotion> _searchResults = [];
  bool _loadingFlights = false;
  String? _flightError;
  DateTime? _departureFrom;
  DateTime? _departureTo;
  Timer? _searchDebounce;

  void _navigateTo(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        break; // already on explore
      case 2:
        Navigator.pushReplacementNamed(context, '/mybookings');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/promo');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/profile');
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    // Don't search flights automatically on init
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _scheduleSearch({bool immediate = false}) {
    _searchDebounce?.cancel();
    if (immediate) {
      _searchFlights();
      return;
    }
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      _searchFlights();
    });
  }

  int _searchGeneration = 0;

  Future<void> _searchFlights([String? query]) async {
    final int currentGeneration = ++_searchGeneration;

    // Check if any filter is set
    final searchTerm = (query ?? _searchController.text).trim();
    final hasOrigin = _originController.text.trim().isNotEmpty;
    final hasDates = _departureFrom != null || _departureTo != null;
    final hasSearch = searchTerm.isNotEmpty;

    if (!hasOrigin && !hasDates && !hasSearch) {
      // No filters set, don't search
      if (mounted && currentGeneration == _searchGeneration) {
        setState(() {
          _searchResults = [];
          _loadingFlights = false;
          _flightError = null;
        });
      }
      return;
    }

    if (mounted && currentGeneration == _searchGeneration) {
      setState(() {
        _loadingFlights = true;
        _flightError = null;
      });
    }

    try {
      List<FlightPromotion> allResults = [];
      if (searchTerm.isNotEmpty) {
        // 1. Generic Search (Flight Number, etc.)
        try {
          if (currentGeneration != _searchGeneration) return;
          var genericResults = await fetchFlightPromotions(
            query: searchTerm,
            origin: _originController.text,
            departureFrom: _departureFrom,
            departureTo: _departureTo,
          );
          
          // Client-side filtering to handle backend ignoring 'q' parameter
          // or to ensure relevance
          final lowerTerm = searchTerm.toLowerCase();
          genericResults = genericResults.where((flight) {
            return flight.flightNumber.toLowerCase().contains(lowerTerm) ||
                   flight.airline.toLowerCase().contains(lowerTerm);
          }).toList();

          allResults.addAll(genericResults);
        } catch (e) {
          print('Generic search error: $e');
        }

        // 2. Search airports by name and fetch flights for each code
        final airports = await AirportSearchService.searchAirportsByName(
          searchTerm,
        );
        final codes = airports
            .where((a) => a['code'] != null && a['code']!.isNotEmpty)
            .map((a) => a['code']!)
            .toList();
        
        // If we found airport codes, fetch flights for them
        if (codes.isNotEmpty) {
          for (final code in codes) {
            if (currentGeneration != _searchGeneration) return; // Optimization
            final results = await fetchFlightPromotions(
              origin: _originController.text,
              destination: code,
              departureFrom: _departureFrom,
              departureTo: _departureTo,
            );
            allResults.addAll(results);
          }
        }

        // If both searches failed (empty results and no airports found), show error
        if (allResults.isEmpty && codes.isEmpty) {
           if (mounted && currentGeneration == _searchGeneration) {
            setState(() {
              _searchResults = [];
              _flightError = 'No flights or airports found for "$searchTerm"';
            });
          }
          return;
        }

        // Deduplicate results based on ID
        final seenIds = <String>{};
        final uniqueResults = <FlightPromotion>[];
        for (var flight in allResults) {
          if (seenIds.add(flight.id)) {
            uniqueResults.add(flight);
          }
        }
        allResults = uniqueResults;
      } else {
        // No search term: fetch flights with origin/date filters
        allResults = await fetchFlightPromotions(
          origin: _originController.text,
          departureFrom: _departureFrom,
          departureTo: _departureTo,
        );
      }
      if (mounted && currentGeneration == _searchGeneration) {
        setState(() => _searchResults = allResults);
      }
    } catch (error) {
      if (mounted && currentGeneration == _searchGeneration) {
        setState(() => _flightError = error.toString());
      }
    } finally {
      if (mounted && currentGeneration == _searchGeneration) {
        setState(() => _loadingFlights = false);
      }
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initialDate = isStart
        ? _departureFrom ?? DateTime.now()
        : _departureTo ?? DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(Duration(days: 1)),
      lastDate: DateTime.now().add(Duration(days: 3650)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.dark(
            primary: Colors.blueAccent,
            onPrimary: Colors.white,
            surface: Color(0xFF0F1B3B),
            onSurface: Colors.white,
          ),
          dialogBackgroundColor: Color(0xFF030B1F),
        ),
        child: child!,
      ),
    );
    if (selected == null) return;
    setState(() {
      if (isStart) {
        _departureFrom = selected;
        if (_departureTo != null && _departureTo!.isBefore(selected)) {
          _departureTo = selected;
        }
      } else {
        _departureTo = selected;
        if (_departureFrom != null && _departureFrom!.isAfter(selected)) {
          _departureFrom = selected;
        }
      }
    });
    _scheduleSearch();
  }

  @override
  Widget build(BuildContext context) {
    final filterSection = Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: _buildFilterRow(),
    );

    return Scaffold(
      backgroundColor: Color(0xFF030B1F),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _HeroHeader(
                controller: _searchController,
                onSearch: () => _scheduleSearch(immediate: true),
                onQueryChanged: (_) => _scheduleSearch(),
                onClearFilters: _clearFilters,
                filtersSection: filterSection,
              ),
            ),
            _buildResultsHeaderSliver(),
            _buildResultsSliver(),
            SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: _currentIndex,
        onTap: _navigateTo,
      ),
    );
  }

  Widget _buildResultsHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Available Promotions',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
        TextButton(
          onPressed: _searchFlights,
          child: Text('Refresh', style: TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }

  SliverToBoxAdapter _buildResultsHeaderSliver() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: _buildResultsHeader(),
      ),
    );
  }

  Widget _buildResultsSliver() {
    if (_loadingFlights) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    if (_flightError != null) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(_flightError!, style: TextStyle(color: Colors.redAccent)),
        ),
      );
    }
    if (_searchResults.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Text(
            _hasAnyFilter()
                ? 'No flights found. Try adjusting your filters.'
                : 'Set filters to search for flights.',
            style: TextStyle(color: Colors.white54),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final flight = _searchResults[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: FlightPromotionCard(
              flight: flight,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FlightDetailsScreen(flight: flight),
                ),
              ),
            ),
          ),
        );
      }, childCount: _searchResults.length),
    );
  }

  void _clearFilters() {
    setState(() {
      _originController.clear();
      _departureFrom = null;
      _departureTo = null;
      _searchController.clear();
    });
    _scheduleSearch(immediate: true);
  }

  Widget _buildFilterRow() {
    const tileHeight = 50.0;
    Widget buildDateTile(String label, DateTime? value, bool isStart) {
      return Expanded(
        child: GestureDetector(
          onTap: () => _pickDate(isStart: isStart),
          child: SizedBox(
            height: tileHeight,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Color(0xFF0F1B3B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      value != null ? _formatDisplayDate(value) : label,
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget buildOriginTile() {
      return Expanded(
        child: SizedBox(
          height: tileHeight,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Color(0xFF0F1B3B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: Row(
              children: [
                Icon(Icons.push_pin, size: 16, color: Colors.white),
                SizedBox(width: 6),
                Expanded(
                  child: Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) async {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      final results = await AirportSearchService.searchAirportsByName(
                        textEditingValue.text,
                      );
                      return results.map((e) => '${e['name']} (${e['code']})');
                    },
                    onSelected: (String selection) {
                      final codeMatch = RegExp(r'\(([^)]+)\)$').firstMatch(selection);
                      final code = codeMatch?.group(1) ?? selection;
                      _originController.text = code;
                      _scheduleSearch();
                    },
                    fieldViewBuilder: (
                      context,
                      controller,
                      focusNode,
                      onFieldSubmitted,
                    ) {
                      if (controller.text != _originController.text) {
                        controller.text = _originController.text;
                      }
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        textCapitalization: TextCapitalization.characters,
                        style: TextStyle(color: Colors.white, fontSize: 12),
                        onChanged: (value) {
                          _originController.text = value;
                          _scheduleSearch();
                        },
                        decoration: InputDecoration.collapsed(
                          hintText: 'Origin',
                          hintStyle: TextStyle(
                            color: Colors.white,
                            letterSpacing: 1.2,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                    optionsViewBuilder: (context, onSelected, options) {
                      return Align(
                        alignment: Alignment.topLeft,
                        child: Material(
                          elevation: 4,
                          color: const Color(0xFF1E2329),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 200),
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (context, index) {
                                final option = options.elementAt(index);
                                return ListTile(
                                  title: Text(
                                    option,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  onTap: () => onSelected(option),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            buildOriginTile(),
            SizedBox(width: 8),
            buildDateTile('From', _departureFrom, true),
            SizedBox(width: 8),
            buildDateTile('To', _departureTo, false),
          ],
        ),
      ],
    );
  }

  String _formatDisplayDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  bool _hasAnyFilter() {
    return _searchController.text.trim().isNotEmpty ||
        _originController.text.trim().isNotEmpty ||
        _departureFrom != null ||
        _departureTo != null;
  }
}

class _HeroHeader extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;
  final ValueChanged<String>? onQueryChanged;
  final VoidCallback onClearFilters;
  final Widget? filtersSection;

  const _HeroHeader({
    Key? key,
    required this.controller,
    required this.onSearch,
    this.onQueryChanged,
    required this.onClearFilters,
    this.filtersSection,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF141A5A), Color(0xFF000C36)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore the most beautiful places around the world',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Your journey begins here. Book flights, plan trips, and explore like never before',
            style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4),
          ),
          SizedBox(height: 24),
          _SearchField(
            controller: controller,
            onSearch: onSearch,
            onChanged: onQueryChanged,
          ),
          if (filtersSection != null) ...[
            SizedBox(height: 16),
            filtersSection!,
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: onClearFilters,
                  child: Text(
                    'Clear filters',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                Row(
                  children: [
                    _HeroIcon(icon: Icons.airplanemode_active),
                    SizedBox(width: 12),
                    _HeroIcon(icon: Icons.landscape),
                    SizedBox(width: 12),
                    _HeroIcon(icon: Icons.celebration),
                  ],
                ),
              ],
            ),
          ] else ...[
            SizedBox(height: 16),
            Row(
              children: [
                _HeroIcon(icon: Icons.airplanemode_active),
                SizedBox(width: 12),
                _HeroIcon(icon: Icons.landscape),
                SizedBox(width: 12),
                _HeroIcon(icon: Icons.celebration),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearch;
  final ValueChanged<String>? onChanged;

  const _SearchField({
    Key? key,
    required this.controller,
    required this.onSearch,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF0F1B3B),
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: controller,
        style: TextStyle(color: Colors.white),
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => onSearch(),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search Flights, Packages or Promos',
          hintStyle: TextStyle(color: Colors.white),
          border: InputBorder.none,
          prefixIcon: Icon(Icons.search, color: Colors.white),
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _HeroIcon extends StatelessWidget {
  final IconData icon;
  const _HeroIcon({Key? key, required this.icon}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(color: Colors.white12, shape: BoxShape.circle),
      child: Icon(icon, color: Colors.white70, size: 20),
    );
  }
}
