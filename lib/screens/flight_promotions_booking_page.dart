import 'package:flutter/material.dart';
import '../services/flight_promotions_service.dart';
import '../services/airport_search_service.dart';
import '../services/booking_service.dart';
import '../utils/auth_service.dart';
import '../widgets/bottom_nav.dart';
import 'package:intl/intl.dart';

class FlightPromotionsBookingPage extends StatefulWidget {
  final String? fromCode;
  final String? fromName;
  final String? toCode;
  final String? toName;
  final DateTime? departureDate;
  final int adults;
  final int children;
  final int infants;
  final String flightClass;
  final String tripType; // 'oneway' o 'roundtrip'
  final int cabinBag;
  final int checkedBag;

  const FlightPromotionsBookingPage({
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
    required this.tripType,
    required this.cabinBag,
    required this.checkedBag,
  });

  @override
  State<FlightPromotionsBookingPage> createState() =>
      _FlightPromotionsBookingPageState();
}

class _FlightPromotionsBookingPageState
    extends State<FlightPromotionsBookingPage> {
  List<FlightPromotion> promotions = [];
  bool loading = true;
  bool showingAlternativeDates = false;
  String _sortOption = 'price_asc'; // 'price_asc', 'price_desc', 'date_asc'

  void _sortPromotions() {
    if (promotions.isEmpty) return;

    setState(() {
      switch (_sortOption) {
        case 'price_asc':
          promotions.sort((a, b) => a.price.compareTo(b.price));
          break;
        case 'price_desc':
          promotions.sort((a, b) => b.price.compareTo(a.price));
          break;
        case 'date_asc':
          promotions.sort((a, b) {
            final dateA = DateTime.parse(a.departureTime);
            final dateB = DateTime.parse(b.departureTime);
            return dateA.compareTo(dateB);
          });
          break;
      }
    });
  }

  Future<void> _makeReservation(FlightPromotion flight) async {
    try {
      // Create simple passenger list based on counts
      List<Map<String, dynamic>> passengers = [];

      // Add adults
      for (int i = 0; i < widget.adults; i++) {
        passengers.add({
          'firstName': 'Adult',
          'lastName': '${i + 1}',
          'documentNumber': 'TEMP${DateTime.now().millisecondsSinceEpoch}$i',
          'documentType': 'PASSPORT',
          'birthDate': '1990-01-01',
          'type': 'ADULT',
        });
      }

      // Add children
      for (int i = 0; i < widget.children; i++) {
        passengers.add({
          'firstName': 'Child',
          'lastName': '${i + 1}',
          'documentNumber':
              'TEMP${DateTime.now().millisecondsSinceEpoch}${widget.adults + i}',
          'documentType': 'PASSPORT',
          'birthDate': '2015-01-01',
          'type': 'CHILD',
        });
      }

      // Add infants
      for (int i = 0; i < widget.infants; i++) {
        passengers.add({
          'firstName': 'Infant',
          'lastName': '${i + 1}',
          'documentNumber':
              'TEMP${DateTime.now().millisecondsSinceEpoch}${widget.adults + widget.children + i}',
          'documentType': 'PASSPORT',
          'birthDate': '2023-01-01',
          'type': 'INFANT',
        });
      }

      // Get user email for contact
      final authService = AuthService();
      final user = await authService.getUser();
      final userEmail = user?['email'];

      final result = await BookingService.createBooking(
        flight: flight,
        adults: widget.adults,
        children: widget.children,
        infants: widget.infants,
        cabinBag: widget.cabinBag,
        checkedBag: widget.checkedBag,
        passengers: passengers,
        contactEmail: userEmail,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking created successfully! ID: ${result['id']}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating booking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  double _calculateTotalPrice(double basePrice) {
    // Adults: full price
    // Children: 75% of price
    // Infants: 10% of price (often they don't pay much)
    final passengerPrice =
        (widget.adults * basePrice) +
        (widget.children * basePrice * 0.75) +
        (widget.infants * basePrice * 0.10);

    // Baggage fees (example prices)
    final cabinBagPrice = widget.cabinBag * 20.0; // 20€ per cabin bag
    final checkedBagPrice = widget.checkedBag * 30.0; // 30€ per checked bag

    return passengerPrice + cabinBagPrice + checkedBagPrice;
  }

  @override
  void initState() {
    super.initState();
    fetchPromotions();
  }

  Future<void> fetchPromotions() async {
    setState(() => loading = true);
    try {
      final results = await fetchFlightPromotions(
        origin: widget.fromCode,
        destination: widget.toCode,
        departureFrom: widget.departureDate,
        departureTo: widget.departureDate,
      );

      if (results.isEmpty && widget.departureDate != null) {
        // No flights for exact date, search ±7 days
        final DateTime dateFrom = widget.departureDate!.subtract(
          Duration(days: 7),
        );
        final DateTime dateTo = widget.departureDate!.add(Duration(days: 7));

        final alternativeResults = await fetchFlightPromotions(
          origin: widget.fromCode,
          destination: widget.toCode,
          departureFrom: dateFrom,
          departureTo: dateTo,
        );

        setState(() {
          promotions = alternativeResults;
          loading = false;
          showingAlternativeDates = true;
        });
        _sortPromotions();
      } else {
        setState(() {
          promotions = results;
          loading = false;
          showingAlternativeDates = false;
        });
        _sortPromotions();
      }
    } catch (e) {
      print('Error fetching promotions: $e');
      setState(() => loading = false);
    }
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('dd/MM/yyyy').format(dateTime);
    } catch (e) {
      return dateTimeString; // Si falla el parsing, retorna l'original
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF23262A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${widget.fromName ?? widget.fromCode} ${widget.tripType == 'roundtrip' ? '⇆' : '→'} ${widget.toName ?? widget.toCode}',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 4),
              Text(
                widget.departureDate != null
                    ? '${widget.departureDate!.day.toString().padLeft(2, '0')}/${widget.departureDate!.month.toString().padLeft(2, '0')}/${widget.departureDate!.year}'
                    : '',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 8),
              Text(
                '${widget.adults} Adult, ${widget.children} Child, ${widget.infants} Infant, ${widget.flightClass}',
                style: TextStyle(color: Colors.white54),
              ),
              if (widget.cabinBag > 0 || widget.checkedBag > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${widget.cabinBag > 0 ? '${widget.cabinBag} Cabin Bag (${widget.cabinBag * 20}€)' : ''}${widget.cabinBag > 0 && widget.checkedBag > 0 ? ', ' : ''}${widget.checkedBag > 0 ? '${widget.checkedBag} Checked Bag (${widget.checkedBag * 30}€)' : ''}',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
              SizedBox(height: 16),
              // Sort Dropdown
              if (promotions.isNotEmpty)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Color(0xFF181A20),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sortOption,
                      dropdownColor: Color(0xFF181A20),
                      icon: Icon(Icons.sort, color: Colors.white70),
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
                        DropdownMenuItem(
                          value: 'date_asc',
                          child: Text('Date: Earliest First'),
                        ),
                      ],
                    ),
                  ),
                ),
              SizedBox(height: 16),
              if (showingAlternativeDates && promotions.isNotEmpty)
                Container(
                  padding: EdgeInsets.all(12),
                  margin: EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Color(0xFF1565C0).withOpacity(0.2),
                    border: Border.all(color: Color(0xFF1565C0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "There's no flights during these dates but you can flight:",
                    style: TextStyle(
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                )
              else if (promotions.isEmpty && !loading)
                Text(
                  'No flights found.',
                  style: TextStyle(color: Colors.white70),
                ),
              if (loading)
                Center(child: CircularProgressIndicator())
              else if (promotions.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    itemCount: promotions.length,
                    itemBuilder: (context, idx) {
                      final promo = promotions[idx];
                      return Container(
                        margin: EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: Color(0xFF181A20),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Airline i Flight Number
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    promo.airline,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Color(0xFF1E88E5).withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: Color(0xFF1E88E5),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      promo.flightNumber,
                                      style: TextStyle(
                                        color: Color(0xFF1E88E5),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),

                              // Route i temps
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          promo.originCode,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          _formatDateTime(promo.departureTime),
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward,
                                    color: Color(0xFF1E88E5),
                                    size: 28,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          promo.destinationCode,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          _formatDateTime(promo.arrivalTime),
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),

                              // Preu i botó
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Total Price',
                                        style: TextStyle(
                                          color: Colors.white54,
                                          fontSize: 12,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        '${_calculateTotalPrice(promo.price).toStringAsFixed(2)} €',
                                        style: TextStyle(
                                          color: Color(0xFF1E88E5),
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  ElevatedButton(
                                    onPressed: () => _makeReservation(promo),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Color(0xFF1E88E5),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      'Reserve',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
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
          ),
        ),
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: -1,
        highlightActive: false,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/explore');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/mybookings');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/profile');
          }
        },
      ),
    );
  }
}
