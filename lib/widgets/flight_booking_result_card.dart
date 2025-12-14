import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/flight_promotions_service.dart';
import '../services/airport_search_service.dart';

class FlightBookingResultCard extends StatefulWidget {
  final FlightPromotion flight;
  final double totalPrice;
  final VoidCallback onReserve;

  const FlightBookingResultCard({
    Key? key,
    required this.flight,
    required this.totalPrice,
    required this.onReserve,
  }) : super(key: key);

  @override
  State<FlightBookingResultCard> createState() => _FlightBookingResultCardState();
}

class _FlightBookingResultCardState extends State<FlightBookingResultCard> {
  String _originName = '';
  String _destinationName = '';

  @override
  void initState() {
    super.initState();
    _originName = widget.flight.originCode;
    _destinationName = widget.flight.destinationCode;
    _fetchCityNames();
  }

  Future<void> _fetchCityNames() async {
    try {
      final origin = await AirportSearchService.getAirportNameByCode(
        widget.flight.originCode,
      );
      final destination = await AirportSearchService.getAirportNameByCode(
        widget.flight.destinationCode,
      );
      if (mounted) {
        setState(() {
          _originName = origin;
          _destinationName = destination;
        });
      }
    } catch (e) {
      print('Error fetching city names: $e');
    }
  }

  String _formatCityName(String name, String code) {
    if (name.toLowerCase() == 'unknown' || name.isEmpty || name == code) {
      return code;
    }
    return '$name ($code)';
  }

  String _formatDateTime(String dateTimeString) {
    try {
      final dateTime = DateTime.parse(dateTimeString);
      return DateFormat('dd/MM/yyyy').format(dateTime);
    } catch (e) {
      return dateTimeString;
    }
  }

  @override
  Widget build(BuildContext context) {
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.flight.airline,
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
                    widget.flight.flightNumber,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatCityName(_originName, widget.flight.originCode),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20, // Reduced slightly to fit long names
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _formatDateTime(widget.flight.departureTime),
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
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatCityName(_destinationName, widget.flight.destinationCode),
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20, // Reduced slightly to fit long names
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _formatDateTime(widget.flight.arrivalTime),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                      '${widget.totalPrice.toStringAsFixed(2)} €',
                      style: TextStyle(
                        color: Color(0xFF1E88E5),
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: widget.onReserve,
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
  }
}
