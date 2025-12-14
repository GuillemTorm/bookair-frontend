import 'package:flutter/material.dart';
import '../../services/flight_promotions_service.dart';
import '../../services/airport_search_service.dart';
import '../../widgets/flight_booking_result_card.dart';
import '../../widgets/bottom_nav.dart';
import '../flight_details_screen.dart';

class NewYearPromoScreen extends StatefulWidget {
  const NewYearPromoScreen({Key? key}) : super(key: key);

  @override
  State<NewYearPromoScreen> createState() => _NewYearPromoScreenState();
}

class _NewYearPromoScreenState extends State<NewYearPromoScreen> {
  // Default: Barcelona, 30/12/2025
  String _originCode = 'BCN';
  DateTime _selectedDate = DateTime(2025, 12, 30);
  String? _destinationCode;
  String _sortOption = 'price_asc'; // 'price_asc', 'price_desc'
  
  List<FlightPromotion> _promotions = [];
  bool _loading = true;
  String? _error;
  
  final TextEditingController _destinationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchPromotions();
  }

  // Popular destinations to filter by default
  static const List<String> _popularCodes = [
    'MAD', 'CDG', 'LHR', 'FCO', 'BER', 'AMS', 'JFK', 'HND', 'DXB', 'SIN',
    'SYD', 'LAX', 'SFO', 'YYZ', 'BKK', 'IST', 'BOM', 'GRU', 'MEX', 'CAI',
    'CPT', 'ICN', 'MIA', 'LAS', 'RIO', 'ATH', 'VIE'
  ];

  Future<void> _fetchPromotions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Fetch flights from BCN on selected date
      final results = await fetchFlightPromotions(
        origin: _originCode,
        destination: _destinationCode,
        departureFrom: _selectedDate,
        departureTo: _selectedDate,
      );

      // If no specific destination is selected, filter by popular ones
      List<FlightPromotion> filtered = results;
      if (_destinationCode == null) {
        filtered = results.where((f) => _popularCodes.contains(f.destinationCode)).toList();
      } else {
        // Strict filtering: if destination IS selected, ensure we only show that destination
        // This prevents the API from returning "random" flights if it finds no matches
        filtered = results.where((f) => f.destinationCode == _destinationCode).toList();
      }

      setState(() {
        _promotions = filtered;
        _loading = false;
      });
      _sortPromotions();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _sortPromotions() {
    if (_promotions.isEmpty) return;
    setState(() {
      if (_sortOption == 'price_asc') {
        _promotions.sort((a, b) => a.price.compareTo(b.price));
      } else {
        _promotions.sort((a, b) => b.price.compareTo(a.price));
      }
    });
  }

  void _onDateChanged(DateTime date) {
    if (_selectedDate == date) return;
    setState(() {
      _selectedDate = date;
    });
    _fetchPromotions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF030B1F),
      appBar: AppBar(
        backgroundColor: Color(0xFF030B1F),
        title: Text('Happy New Year Promo', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Filters Section
          Container(
            padding: EdgeInsets.all(16),
            color: Color(0xFF0A162D),
            child: Column(
              children: [
                // Date Toggle
                Row(
                  children: [
                    Expanded(
                      child: _DateToggleButton(
                        label: '30 Dec 2025',
                        isSelected: _selectedDate.day == 30,
                        onTap: () => _onDateChanged(DateTime(2025, 12, 30)),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _DateToggleButton(
                        label: '31 Dec 2025',
                        isSelected: _selectedDate.day == 31,
                        onTap: () => _onDateChanged(DateTime(2025, 12, 31)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                
                // Destination Filter & Sort
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(8),
                        ),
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
                            final code = codeMatch?.group(1);
                            if (code != null) {
                              setState(() {
                                _destinationCode = code;
                                _destinationController.text = selection;
                              });
                              _fetchPromotions();
                            }
                          },
                          fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                             // Sync controller if needed
                             if (_destinationCode == null && controller.text.isEmpty) {
                               // Keep empty
                             }
                             return TextField(
                               controller: controller,
                               focusNode: focusNode,
                               style: TextStyle(color: Colors.white),
                               decoration: InputDecoration(
                                 hintText: 'Filter by Destination',
                                 hintStyle: TextStyle(color: Colors.white54),
                                 border: InputBorder.none,
                                 prefixIcon: Icon(Icons.search, color: Colors.white54),
                                 contentPadding: EdgeInsets.symmetric(vertical: 14),
                                 suffixIcon: _destinationCode != null 
                                   ? IconButton(
                                       icon: Icon(Icons.clear, color: Colors.white54),
                                       onPressed: () {
                                         controller.clear();
                                         setState(() {
                                           _destinationCode = null;
                                         });
                                         _fetchPromotions();
                                       },
                                     )
                                   : null,
                               ),
                             );
                          },
                          optionsViewBuilder: (context, onSelected, options) {
                            return Align(
                              alignment: Alignment.topLeft,
                              child: Material(
                                elevation: 4,
                                color: Color(0xFF1E2329),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(maxHeight: 200, maxWidth: 300),
                                  child: ListView.builder(
                                    padding: EdgeInsets.zero,
                                    shrinkWrap: true,
                                    itemCount: options.length,
                                    itemBuilder: (context, index) {
                                      final option = options.elementAt(index);
                                      return ListTile(
                                        title: Text(option, style: TextStyle(color: Colors.white)),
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
                    ),
                    SizedBox(width: 12),
                    Container(
                      height: 48,
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _sortOption,
                          dropdownColor: Color(0xFF181A20),
                          icon: Icon(Icons.sort, color: Colors.white),
                          style: TextStyle(color: Colors.white),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              setState(() {
                                _sortOption = newValue;
                                _sortPromotions();
                              });
                            }
                          },
                          items: [
                            DropdownMenuItem(
                              value: 'price_asc',
                              child: Text('Price: Low to High'),
                            ),
                            DropdownMenuItem(
                              value: 'price_desc',
                              child: Text('Price: High to Low'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Results List
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text('Error: $_error', style: TextStyle(color: Colors.red)))
                    : _promotions.isEmpty
                        ? Center(
                            child: Text(
                              'No flights found for this date/destination.',
                              style: TextStyle(color: Colors.white54),
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(16),
                            itemCount: _promotions.length,
                            itemBuilder: (context, index) {
                              final flight = _promotions[index];
                              return FlightBookingResultCard(
                                flight: flight,
                                totalPrice: flight.price, // Base price for 1 adult
                                onReserve: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => FlightDetailsScreen(
                                        flight: flight,
                                        initialAdults: 1,
                                        initialChildren: 0,
                                        initialInfants: 0,
                                        initialCheckedBags: 1,
                                        initialCarryOns: 1,
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _DateToggleButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _DateToggleButton({
    Key? key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Color(0xFF1E88E5) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Color(0xFF1E88E5) : Colors.white24,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
