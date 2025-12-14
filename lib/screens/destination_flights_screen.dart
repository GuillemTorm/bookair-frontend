import 'package:flutter/material.dart';
import '../services/flight_promotions_service.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/flight_promotion_card.dart';
import '../services/airport_search_service.dart';
import 'package:intl/intl.dart';
import 'flight_details_screen.dart';

class DestinationFlightsScreen extends StatefulWidget {
  final String cityCode;
  final String cityName;

  const DestinationFlightsScreen({
    Key? key,
    required this.cityCode,
    required this.cityName,
  }) : super(key: key);

  @override
  State<DestinationFlightsScreen> createState() =>
      _DestinationFlightsScreenState();
}

class _DestinationFlightsScreenState extends State<DestinationFlightsScreen> {
  static const Color _background = Color(0xFF030B1F);
  static const Color _cardColor = Color(0xFF0A162D);

  List<FlightPromotion> _flights = [];
  bool _loading = true;
  String? _error;
  
  // Filters
  String? _filterCityCode;
  DateTime? _filterDate;
  String _sortOption = 'price_asc';
  final TextEditingController _cityFilterController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchFlights();
  }

  Future<void> _fetchFlights() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final normalizedCode = widget.cityCode.toUpperCase();
      
      // Fetch flights TO the city and FROM the city separately
      // We pass the date filter to the API if present
      final inboundFuture = fetchFlightPromotions(
        destination: normalizedCode,
        departureFrom: _filterDate,
        departureTo: _filterDate,
      );
      final outboundFuture = fetchFlightPromotions(
        origin: normalizedCode,
        departureFrom: _filterDate,
        departureTo: _filterDate,
      );
      
      final results = await Future.wait([inboundFuture, outboundFuture]);
      
      final inbound = results[0];
      final outbound = results[1];
      
      // Combine and deduplicate based on ID
      final Map<String, FlightPromotion> uniqueFlights = {};
      for (var f in inbound) uniqueFlights[f.id] = f;
      for (var f in outbound) uniqueFlights[f.id] = f;
      
      // Filter to ensure relevance
      var filtered = uniqueFlights.values.where((f) {
         return f.originCode.toUpperCase() == normalizedCode || 
                f.destinationCode.toUpperCase() == normalizedCode;
      }).toList();

      // Apply Partner City Filter
      if (_filterCityCode != null) {
        filtered = filtered.where((f) {
          final otherCity = f.originCode == normalizedCode ? f.destinationCode : f.originCode;
          return otherCity == _filterCityCode;
        }).toList();
      }
      
      // Apply Sorting
      if (_sortOption == 'price_asc') {
        filtered.sort((a, b) => a.price.compareTo(b.price));
      } else {
        filtered.sort((a, b) => b.price.compareTo(a.price));
      }
      
      _flights = filtered;
      
    } catch (error) {
      _error = error.toString();
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                children: [
                   // Filters Row
                   Row(
                     children: [
                       // City Filter
                       Expanded(
                         flex: 2,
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
                                   _filterCityCode = code;
                                   _cityFilterController.text = selection;
                                 });
                                 _fetchFlights();
                               }
                             },
                             fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                                if (_filterCityCode == null && controller.text.isEmpty) {
                                  // Keep empty
                                }
                                return TextField(
                                  controller: controller,
                                  focusNode: focusNode,
                                  style: TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Filter City',
                                    hintStyle: TextStyle(color: Colors.white54),
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.search, color: Colors.white54),
                                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                                    suffixIcon: _filterCityCode != null 
                                      ? IconButton(
                                          icon: Icon(Icons.clear, color: Colors.white54),
                                          onPressed: () {
                                            controller.clear();
                                            setState(() {
                                              _filterCityCode = null;
                                            });
                                            _fetchFlights();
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
                       SizedBox(width: 8),
                       
                       // Date Filter
                       Expanded(
                         flex: 1,
                         child: GestureDetector(
                           onTap: () async {
                             final picked = await showDatePicker(
                               context: context,
                               initialDate: _filterDate ?? DateTime.now(),
                               firstDate: DateTime.now(),
                               lastDate: DateTime.now().add(Duration(days: 365)),
                               builder: (context, child) {
                                 return Theme(
                                   data: ThemeData.dark().copyWith(
                                     colorScheme: ColorScheme.dark(
                                       primary: Color(0xFF1E88E5),
                                       onPrimary: Colors.white,
                                       surface: Color(0xFF181A20),
                                       onSurface: Colors.white,
                                     ),
                                     dialogBackgroundColor: Color(0xFF181A20),
                                   ),
                                   child: child!,
                                 );
                               },
                             );
                             if (picked != null) {
                               setState(() {
                                 _filterDate = picked;
                               });
                               _fetchFlights();
                             }
                           },
                           child: Container(
                             height: 48,
                             decoration: BoxDecoration(
                               color: _filterDate != null ? Color(0xFF1E88E5) : Colors.white10,
                               borderRadius: BorderRadius.circular(8),
                               border: Border.all(color: Colors.white24),
                             ),
                             alignment: Alignment.center,
                             child: Text(
                               _filterDate != null 
                                 ? DateFormat('dd/MM').format(_filterDate!) 
                                 : 'Date',
                               style: TextStyle(
                                 color: Colors.white, 
                                 fontWeight: _filterDate != null ? FontWeight.bold : FontWeight.normal
                               ),
                             ),
                           ),
                         ),
                       ),
                       if (_filterDate != null)
                         Padding(
                           padding: const EdgeInsets.only(left: 4),
                           child: GestureDetector(
                             onTap: () {
                               setState(() {
                                 _filterDate = null;
                               });
                               _fetchFlights();
                             },
                             child: Icon(Icons.clear, color: Colors.white54, size: 20),
                           ),
                         ),
                       SizedBox(width: 8),

                       // Sort Filter
                       Container(
                         height: 48,
                         padding: EdgeInsets.symmetric(horizontal: 8),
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
                                   _fetchFlights(); // Re-sort
                                 });
                               }
                             },
                             items: [
                               DropdownMenuItem(
                                 value: 'price_asc',
                                 child: Text('Low'),
                               ),
                               DropdownMenuItem(
                                 value: 'price_desc',
                                 child: Text('High'),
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
            _buildHeroCard(media),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: _buildResultsSection(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: -1,
        highlightActive: false,
        onTap: _handleNavTap,
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              style: const TextStyle(color: Colors.redAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _fetchFlights,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_flights.isEmpty) {
      return const Center(
        child: Text(
          'No flights found for this city yet.',
          style: TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final flight = _flights[index];
        return FlightPromotionCard(
          flight: flight,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FlightDetailsScreen(flight: flight),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: _flights.length,
    );
  }

  Widget _buildHeroCard(MediaQueryData media) {
    final heroHeight = media.size.width * 0.45;
    final heroHeightValue = heroHeight.clamp(140.0, 220.0);
    final routeCount = _flights.length;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      height: heroHeightValue,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF16264F), Color(0xFF030B1F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Curated routes for ${widget.cityName}',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Browse ${routeCount == 1 ? '1 flight' : '$routeCount flights'} that connect here today.',
                  style: TextStyle(color: Colors.white70),
                ),
                const Spacer(),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: const [
                    _HeroChip(label: 'Best deals'),
                    _HeroChip(label: 'New routes'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: _cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Center(
              child: Icon(Icons.flight_takeoff, color: Colors.white, size: 36),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available connections',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Expanded(child: _buildResults()),
      ],
    );
  }

  void _handleNavTap(int index) {
    if (index == 0) {
      Navigator.pushReplacementNamed(context, '/home');
      return;
    }
    if (index == 1) {
      Navigator.pushReplacementNamed(context, '/explore');
      return;
    }
    if (index == 2) {
      Navigator.pushReplacementNamed(context, '/mybookings');
      return;
    }
    if (index == 3) {
      Navigator.pushReplacementNamed(context, '/promo');
      return;
    }
    if (index == 4) {
      Navigator.pushReplacementNamed(context, '/profile');
      return;
    }
  }
}

class _HeroChip extends StatelessWidget {
  final String label;
  const _HeroChip({Key? key, required this.label}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white70, fontSize: 11),
      ),
    );
  }
}
