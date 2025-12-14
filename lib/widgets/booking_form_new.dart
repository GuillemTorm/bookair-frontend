import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'passenger_class_dropdown.dart';
import '../services/airport_search_service.dart';
import '../services/route_service.dart';
import '../screens/flight_promotions_booking_page.dart';

class BookingFormNew extends StatefulWidget {
  const BookingFormNew({Key? key}) : super(key: key);

  @override
  State<BookingFormNew> createState() => _BookingFormNewState();
}

class _BookingFormNewState extends State<BookingFormNew> {
  String tripType = 'oneway';
  String? selectedOrigin; // Mostra "Barcelona (BCN)"
  String? selectedOriginCode; // Guarda "BCN"
  String? selectedDestination; // Mostra "Madrid (MAD)"
  String? selectedDestinationCode; // Guarda "MAD"
  DateTime? departureDate;
  DateTime? returnDate;
  int adults = 1;
  int children = 0;
  int infants = 0;
  String cabinClass = 'Economy';
  int cabinBag = 0;
  int checkedBag = 0;

  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  int _destinationSearchId = 0;

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isDeparture) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2027),
    );
    if (picked != null) {
      setState(() {
        if (isDeparture) {
          departureDate = picked;
        } else {
          returnDate = picked;
        }
      });
    }
  }

  void _search() {
    print(
      'DEBUG: origin=$selectedOriginCode, destination=$selectedDestinationCode, departureDate=$departureDate',
    );

    if (_originController.text.isEmpty ||
        _destinationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlightPromotionsBookingPage(
          fromCode: selectedOriginCode ?? _originController.text,
          fromName: selectedOrigin?.split('(')[0].trim() ?? _originController.text,
          toCode: selectedDestinationCode ?? _destinationController.text,
          toName:
              selectedDestination?.split('(')[0].trim() ??
              _destinationController.text,
          departureDate: departureDate,
          adults: adults,
          children: children,
          infants: infants,
          flightClass: cabinClass,
          tripType: tripType,
          cabinBag: cabinBag,
          checkedBag: checkedBag,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (BuildContext innerContext) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0F1419),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Type Selector
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => tripType = 'oneway'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tripType == 'oneway'
                              ? Color(0xFF1E88E5)
                              : Color(0xFF1E2329),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'One way',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => tripType = 'roundtrip'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tripType == 'roundtrip'
                              ? Color(0xFF1E88E5)
                              : Color(0xFF1E2329),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'Round trip',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Origin Autocomplete
              const Text(
                'From',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Autocomplete<String>(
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
                  setState(() {
                    selectedOrigin = selection;
                    final codeMatch = RegExp(
                      r'\(([^)]+)\)$',
                    ).firstMatch(selection);
                    selectedOriginCode = codeMatch?.group(1);
                    selectedDestination = null;
                    selectedDestinationCode = null;
                    _destinationController.clear();
                  });
                },
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                      _originController.text = controller.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Escriu per cercar (ex: Barcelona)',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF181A20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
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
              const SizedBox(height: 16),

              // Destination Autocomplete
              const Text(
                'To',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              Autocomplete<String>(
                optionsBuilder: (TextEditingValue textEditingValue) async {
                  // if (textEditingValue.text.isEmpty) {
                  //   return const Iterable<String>.empty();
                  // }
                  if (selectedOriginCode != null) {
                    // Debouncing logic
                    final currentSearchId = ++_destinationSearchId;
                    if (textEditingValue.text.isNotEmpty) {
                      await Future.delayed(const Duration(milliseconds: 300));
                      if (currentSearchId != _destinationSearchId) {
                        return const Iterable<String>.empty();
                      }
                    }
                    
                    return await RouteService.searchDestinations(
                      selectedOriginCode!,
                      textEditingValue.text,
                      limit: 10,
                    );
                  }
                  final results = await AirportSearchService.searchAirportsByName(
                    textEditingValue.text,
                  );
                  return results.map((e) => '${e['name']} (${e['code']})');
                },
                onSelected: (String selection) {
                  setState(() {
                    selectedDestination = selection;
                    final codeMatch = RegExp(
                      r'\(([^)]+)\)$',
                    ).firstMatch(selection);
                    selectedDestinationCode = codeMatch?.group(1);
                  });
                },
                fieldViewBuilder:
                    (context, controller, focusNode, onFieldSubmitted) {
                      _destinationController.text = controller.text;
                      return TextField(
                        controller: controller,
                        focusNode: focusNode,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Escriu per cercar destinació',
                          hintStyle: const TextStyle(color: Colors.white54),
                          filled: true,
                          fillColor: const Color(0xFF181A20),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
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
              const SizedBox(height: 16),

              // Departure Date
              const Text(
                'Departure',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _selectDate(innerContext, true),
                child: Container(
                  decoration: BoxDecoration(
                    color: Color(0xFF181A20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.white70),
                      const SizedBox(width: 12),
                      Text(
                        departureDate == null
                            ? 'Select date'
                            : DateFormat('MMM dd, yyyy').format(departureDate!),
                        style: TextStyle(
                          color: departureDate == null
                              ? Colors.white54
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Return Date (only for round trip)
              if (tripType == 'roundtrip') ...[
                const Text(
                  'Return',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _selectDate(innerContext, false),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color(0xFF181A20),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, color: Colors.white70),
                        const SizedBox(width: 12),
                        Text(
                          returnDate == null
                              ? 'Select date'
                              : DateFormat('MMM dd, yyyy').format(returnDate!),
                          style: TextStyle(
                            color: returnDate == null
                                ? Colors.white54
                                : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Passengers and Class
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Passengers & Class',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: innerContext,
                              builder: (context) => PassengerClassDropdown(
                                onDone:
                                    (
                                      newAdults,
                                      newChildren,
                                      newInfants,
                                      newClass,
                                      newCabinBag,
                                      newCheckedBag,
                                    ) {
                                      setState(() {
                                        adults = newAdults;
                                        children = newChildren;
                                        infants = newInfants;
                                        cabinClass = newClass;
                                        cabinBag = newCabinBag;
                                        checkedBag = newCheckedBag;
                                      });
                                      Navigator.pop(context);
                                    },
                              ),
                            );
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: Color(0xFF181A20),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.people, color: Colors.white70),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    '$adults Adults${children > 0 ? ', $children Children' : ''}${infants > 0 ? ', $infants Infants' : ''} • $cabinClass',
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Search Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _search,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1E88E5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Search Flights',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
