import 'package:flutter/material.dart';
import '../widgets/bottom_nav.dart';
import '../services/booking_service.dart';
import '../services/airport_search_service.dart';
import 'package:intl/intl.dart';
import 'booking_details_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  List<dynamic> _bookings = [];
  bool _loading = true;
  String? _error;

  Map<String, String> _cityNames = {};

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final bookings = await BookingService.getUserBookings();
      
      // Fetch city names for all bookings
      final names = <String, String>{};
      for (final booking in bookings) {
        final origin = booking['origin'];
        final destination = booking['destination'];
        
        if (origin != null && !names.containsKey(origin)) {
          names[origin] = await AirportSearchService.getAirportNameByCode(origin);
        }
        if (destination != null && !names.containsKey(destination)) {
          names[destination] = await AirportSearchService.getAirportNameByCode(destination);
        }
      }

      setState(() {
        _bookings = bookings;
        _cityNames = names;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _formatDateTime(String? dateTimeString) {
    if (dateTimeString == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('E, MMM dd\nh:mm a').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  String _formatDate(String? dateTimeString) {
    if (dateTimeString == null) return 'N/A';
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('dd MMM yyyy').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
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
          'My Tickets',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: 16, horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All your active tickets and waiting for payment',
                  style: TextStyle(color: Colors.white70),
                ),
                SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('All', true),
                      _buildFilterChip('Active', false),
                      _buildFilterChip('Waiting Payment', false),
                      _buildFilterChip('Expired', false),
                      _buildFilterChip('Abroad', false),
                      _buildFilterChip('International', false),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(color: Color(0xFF1E88E5)),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, color: Colors.red, size: 48),
                        SizedBox(height: 16),
                        Text(
                          'Error loading bookings',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            _error!,
                            style: TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadBookings,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1E88E5),
                          ),
                          child: Text(
                            'Retry',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  )
                : _bookings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.airplane_ticket_outlined,
                          color: Colors.white54,
                          size: 64,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No bookings yet',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Book your first flight to see it here',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadBookings,
                    color: Color(0xFF1E88E5),
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      itemCount: _bookings.length,
                      itemBuilder: (context, index) {
                        final booking = _bookings[index];
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < _bookings.length - 1 ? 16 : 0,
                          ),
                          child: _buildTicketCard(
                            booking: booking, // Pass the full booking object
                            bookingId: booking['id']?.toString() ?? 'N/A',
                            from: _cityNames[booking['origin']] ?? 'Unknown',
                            fromCode: booking['origin'] ?? '',
                            to: _cityNames[booking['destination']] ?? 'Unknown',
                            toCode: booking['destination'] ?? '',
                            flightNumber: booking['flightNumber'] ?? 'N/A',
                            departure: _formatDateTime(
                              booking['departureTime'],
                            ),
                            arrival: _formatDateTime(booking['arrivalTime']),
                            aircraft: booking['aircraftType'] ?? 'N/A',
                            classType: 'Economy',
                            price:
                                '€${(booking['totalPrice'] ?? 0).toStringAsFixed(2)}',
                            adults: booking['adults'] ?? 0,
                            children: booking['children'] ?? 0,
                            infants: booking['infants'] ?? 0,
                            airline: booking['airline'] ?? 'Unknown',
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNav(
        currentIndex: 2,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/explore');
              break;
            case 2:
              // Already on My Bookings
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/promo');
              break;
            case 4:
              Navigator.pushReplacementNamed(context, '/profile');
              break;
          }
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, bool selected) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: Colors.white)),
        selected: selected,
        backgroundColor: Color(0xFF223E8A),
        selectedColor: Color(0xFF1565C0),
        onSelected: (_) {},
      ),
    );
  }

  Widget _buildTicketCard({
    required Map<String, dynamic> booking, // Pass full booking object
    required String bookingId,
    required String from,
    required String fromCode,
    required String to,
    required String toCode,
    required String flightNumber,
    required String departure,
    required String arrival,
    required String aircraft,
    required String classType,
    required String price,
    required int adults,
    required int children,
    required int infants,
    required String airline,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF181A20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                airline,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(0xFF1E88E5).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Color(0xFF1E88E5)),
                ),
                child: Text(
                  flightNumber,
                  style: TextStyle(
                    color: Color(0xFF1E88E5),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            'Booking ID: $bookingId',
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              _buildAirportInfo(from, fromCode, departure),
              Expanded(
                child: Column(
                  children: [
                    Icon(Icons.flight, color: Colors.white54, size: 32),
                    SizedBox(height: 4),
                    Text(
                      aircraft,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    SizedBox(height: 2),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey[800],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        classType,
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              _buildAirportInfo(to, toCode, arrival),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.blueGrey),
                  ),
                  child: Text(
                    '$adults Adults • $children Children • $infants Infants',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Total Price',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                  Text(
                    price,
                    style: TextStyle(
                      color: Color(0xFF1E88E5),
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1E88E5),
              padding: EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              minimumSize: Size(double.infinity, 0),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BookingDetailsScreen(
                    booking: booking,
                    originCity: from,
                    destinationCity: to,
                  ),
                ),
              );
            },
            child: Text(
              'VIEW DETAILS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirportInfo(String city, String code, String date) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formatCityName(city, code),
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        Text(
          code,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2),
        Text(date, style: TextStyle(color: Colors.white54, fontSize: 12)),
      ],
    );
  }

  String _formatCityName(String name, String code) {
    if (name.toLowerCase() == 'unknown' || name.isEmpty || name == code) {
      return code;
    }
    return '$name ($code)';
  }
}
