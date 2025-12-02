import 'package:flutter/material.dart';

import '../../services/flight_promotions_service.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/flight_price_filter.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({Key? key}) : super(key: key);

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final List<FlightPromotion> _allFlights = [];
  final List<FlightPromotion> _filteredFlights = [];
  bool _loading = true;
  bool _hasChosenPrice = false;
  String? _error;
  double? _selectedMaxPrice;
  double _minPrice = 0;
  double _maxPrice = 0;
  bool _sortDescending = true;

  @override
  void initState() {
    super.initState();
    fetchPromotions();
  }

  Future<void> fetchPromotions() async {
    setState(() {
      _loading = true;
      _error = null;
      _hasChosenPrice = false;
      _filteredFlights.clear();
    });
    try {
      final flights = await fetchFlightPromotions();
      _allFlights
        ..clear()
        ..addAll(flights);
      if (_allFlights.isEmpty) {
        setState(() {
          _loading = false;
          _maxPrice = 0;
          _minPrice = 0;
        });
        return;
      }
      _minPrice = _allFlights
          .map((f) => f.price)
          .reduce((a, b) => a < b ? a : b);
      _maxPrice = _allFlights
          .map((f) => f.price)
          .reduce((a, b) => a > b ? a : b);
      _selectedMaxPrice ??= _maxPrice;
      setState(() {
        _loading = false;
      });
    } catch (err) {
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  void _applyFilter() {
    if (_selectedMaxPrice == null) return;
    setState(() {
      _hasChosenPrice = true;
      _filteredFlights
        ..clear()
        ..addAll(
          _allFlights
              .where((flight) => flight.price <= _selectedMaxPrice!)
              .toList(),
        );
      _filteredFlights.sort(
        (a, b) => _sortDescending
            ? b.price.compareTo(a.price)
            : a.price.compareTo(b.price),
      );
    });
  }

  void _setSortOrder(bool descending) {
    if (_sortDescending == descending) return;
    setState(() {
      _sortDescending = descending;
      _filteredFlights.sort(
        (a, b) => _sortDescending
            ? b.price.compareTo(a.price)
            : a.price.compareTo(b.price),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF071233),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Pricing',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchPromotions,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 12),
            Text(
              'Filter flights by maximum price',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 16),
            _buildFilterCard(),
            SizedBox(height: 16),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Explore tab coming soon.')),
              );
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/mybookings');
              break;
            case 3:
              // already here
              break;
            case 4:
              Navigator.pushReplacementNamed(context, '/profile');
              break;
          }
        },
      ),
    );
  }

  Widget _buildFilterCard() {
    return FlightPriceFilter(
      hasFlights: _allFlights.isNotEmpty,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
      selectedMaxPrice: _selectedMaxPrice,
      onPriceChanged: (value) => setState(() => _selectedMaxPrice = value),
      onApply: _applyFilter,
    );
  }

  Widget _buildContent() {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: Colors.white));
    }
    if (_error != null) {
      return Center(
        child: Text(
          'Error loading promotions: $_error',
          style: TextStyle(color: Colors.redAccent),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (!_hasChosenPrice) {
      return Center(
        child: Text(
          'Select a price limit to reveal available promotions.',
          style: TextStyle(color: Colors.white54),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (_filteredFlights.isEmpty) {
      return Center(
        child: Text(
          'No flights found under that price.',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSortControls(),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.zero,
            itemCount: _filteredFlights.length,
            separatorBuilder: (_, __) => SizedBox(height: 12),
            itemBuilder: (context, index) {
              final flight = _filteredFlights[index];
              return Card(
                color: Color(0xFF11162A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            flight.flightNumber,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Spacer(),
                          Text(
                            '€${flight.price.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '${flight.originCode} → ${flight.destinationCode}',
                        style: TextStyle(color: Colors.white70),
                      ),
                      SizedBox(height: 6),
                      Text(
                        '${flight.airline} · ${flight.aircraftType}',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.flight_takeoff,
                            color: Colors.white54,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Departs: ${flight.departureTime}',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.flight_land,
                            color: Colors.white54,
                            size: 18,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Arrives: ${flight.arrivalTime}',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSortControls() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: FittedBox(
        alignment: Alignment.centerLeft,
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            Text('Sort by price:', style: TextStyle(color: Colors.white70)),
            SizedBox(width: 8),
            ChoiceChip(
              padding: EdgeInsets.symmetric(horizontal: 8),
              labelStyle: TextStyle(
                fontSize: 12,
                color: !_sortDescending ? Colors.white : Colors.white70,
              ),
              label: Text('Cheapest first'),
              selected: !_sortDescending,
              backgroundColor: Color(0xFF1E263A),
              selectedColor: Color(0xFF3B82F6),
              onSelected: (_) => _setSortOrder(false),
            ),
            SizedBox(width: 6),
            ChoiceChip(
              padding: EdgeInsets.symmetric(horizontal: 8),
              labelStyle: TextStyle(
                fontSize: 12,
                color: _sortDescending ? Colors.white : Colors.white70,
              ),
              label: Text('Most expensive'),
              selected: _sortDescending,
              backgroundColor: Color(0xFF1E263A),
              selectedColor: Color(0xFF3B82F6),
              onSelected: (_) => _setSortOrder(true),
            ),
          ],
        ),
      ),
    );
  }
}
