import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/booking_service.dart';

class BookingDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> booking;
  final String originCity;
  final String destinationCity;

  const BookingDetailsScreen({
    Key? key,
    required this.booking,
    required this.originCity,
    required this.destinationCity,
  }) : super(key: key);

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late Map<String, dynamic> _booking;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
    _fetchFullDetails();
  }

  Future<void> _fetchFullDetails() async {
    try {
      final id = _booking['id'];
      if (id != null) {
        final fullDetails = await BookingService.getBookingById(id.toString());
        if (mounted) {
          setState(() {
            _booking = fullDetails;
            _loading = false;
          });
        }
      }
    } catch (e) {
      print('Error fetching full booking details: $e');
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      return DateFormat('EEE, MMM d, yyyy').format(DateTime.parse(dateStr));
    } catch (e) {
      return dateStr;
    }
  }

  String _formatTime(String? dateStr) {
    if (dateStr == null) return 'N/A';
    try {
      return DateFormat('h:mm a').format(DateTime.parse(dateStr));
    } catch (e) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final flightNumber = _booking['flightNumber'] ?? 'N/A';
    final airline = _booking['airline'] ?? 'Unknown Airline';
    final originCode = _booking['origin'] ?? '';
    final destCode = _booking['destination'] ?? '';
    final departureTime = _booking['departureTime'];
    final arrivalTime = _booking['arrivalTime'];
    final price = _booking['totalPrice'] ?? 0.0;
    
    final cabinBags = _booking['cabinBag'] ?? 0;
    final checkedBags = _booking['checkedBag'] ?? 0;

    final passengers = _booking['passengers'] as List<dynamic>? ?? [];

    return Scaffold(
      backgroundColor: Color(0xFF030B1F),
      appBar: AppBar(
        backgroundColor: Color(0xFF030B1F),
        title: Text('Booking Details', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading && passengers.isEmpty
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Flight Header Card
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF0A162D),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(airline, style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Color(0xFF1E88E5).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(flightNumber, style: TextStyle(color: Color(0xFF1E88E5), fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildAirportColumn(widget.originCity, originCode, departureTime),
                            Icon(Icons.flight_takeoff, color: Colors.white54, size: 32),
                            _buildAirportColumn(widget.destinationCity, destCode, arrivalTime),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Baggage Section
                  Text('Baggage Information', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Color(0xFF0A162D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoItem(Icons.backpack, 'Cabin Bags', '$cabinBags included'),
                        Container(width: 1, height: 40, color: Colors.white12),
                        _buildInfoItem(Icons.luggage, 'Checked Bags', '$checkedBags included'),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Passengers Section
                  if (passengers.isNotEmpty) ...[
                    Text('Passengers', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF0A162D),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: passengers.length,
                        separatorBuilder: (_, __) => Divider(color: Colors.white12, height: 1),
                        itemBuilder: (context, index) {
                          final p = passengers[index];
                          final name = '${p['firstName']} ${p['lastName']}';
                          final type = p['type'] ?? 'Adult';
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.white10,
                              child: Icon(Icons.person, color: Colors.white),
                            ),
                            title: Text(name, style: TextStyle(color: Colors.white)),
                            subtitle: Text(type, style: TextStyle(color: Colors.white54)),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 20),
                  ],

                  // Payment Info
                  Text('Payment Summary', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Color(0xFF0A162D),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Amount', style: TextStyle(color: Colors.white70)),
                        Text(
                          '€${price.toStringAsFixed(2)}',
                          style: TextStyle(color: Color(0xFF1E88E5), fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildAirportColumn(String city, String code, String? dateStr) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(code, style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        SizedBox(height: 4),
        Text(city, style: TextStyle(color: Colors.white70, fontSize: 14)),
        SizedBox(height: 8),
        Text(_formatDate(dateStr), style: TextStyle(color: Colors.white54, fontSize: 12)),
        Text(_formatTime(dateStr), style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70),
        SizedBox(height: 8),
        Text(label, style: TextStyle(color: Colors.white54, fontSize: 12)),
        SizedBox(height: 4),
        Text(value, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
