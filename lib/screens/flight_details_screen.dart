import 'package:flutter/material.dart';
import '../services/flight_promotions_service.dart';
import '../widgets/bottom_nav.dart';
import '../services/booking_service.dart';
import '../utils/auth_service.dart';
import '../services/airport_search_service.dart';

class FlightDetailsScreen extends StatefulWidget {
  final FlightPromotion flight;
  final int initialAdults;
  final int initialChildren;
  final int initialInfants;
  final int initialCheckedBags;
  final int initialCarryOns;

  const FlightDetailsScreen({
    Key? key,
    required this.flight,
    this.initialAdults = 1,
    this.initialChildren = 0,
    this.initialInfants = 0,
    this.initialCheckedBags = 1,
    this.initialCarryOns = 1,
  }) : super(key: key);

  @override
  State<FlightDetailsScreen> createState() => _FlightDetailsScreenState();
}

class _FlightDetailsScreenState extends State<FlightDetailsScreen> {
  static const Color _background = Color(0xFF030B1F);
  static const Color _panelColor = Color(0xFF11182F);
  static const double _childMultiplier = 0.5;
  static const double _infantMultiplier = 0.2;
  static const double _checkedBagPrice = 20.0;
  static const double _cabinBagPrice = 35.0;

  late int _adults;
  late int _children;
  late int _infants;
  late int _checkedBags;
  late int _carryOns;

  String _originName = '';
  String _destinationName = '';

  @override
  void initState() {
    super.initState();
    _adults = widget.initialAdults;
    _children = widget.initialChildren;
    _infants = widget.initialInfants;
    _checkedBags = widget.initialCheckedBags;
    _carryOns = widget.initialCarryOns;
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

  double get _childFare => widget.flight.price * _childMultiplier;
  double get _infantFare => widget.flight.price * _infantMultiplier;

  double get _baggageTotal =>
      (_checkedBags * _checkedBagPrice) + (_carryOns * _cabinBagPrice);

  String get _priceSummary {
    final total =
        (_adults * widget.flight.price) +
        (_children * _childFare) +
        (_infants * _infantFare) +
        _baggageTotal;
    return '${total.toStringAsFixed(2)} €';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 16),
          children: [
            _buildSummaryPanel(),
            const SizedBox(height: 16),
            _buildSectionTitle('Flight information'),
            _buildInfoRow('Flight number', widget.flight.flightNumber),
            _buildInfoRow('Airline', widget.flight.airline),
            _buildInfoRow('Aircraft', widget.flight.aircraftType),
            _buildInfoRow('Terminal', widget.flight.terminal),
            _buildInfoRow(
              'Stops',
              widget.flight.stops == 0
                  ? 'Direct'
                  : '${widget.flight.stops} stops',
            ),
            const SizedBox(height: 12),
            _buildSectionTitle('Departure & arrival'),
            _buildInfoRow(
              'Departure',
              formatDateOnly(widget.flight.departureTime),
            ),
            _buildInfoRow('Arrival', formatDateOnly(widget.flight.arrivalTime)),
            const SizedBox(height: 12),
            _buildSectionTitle('Passengers'),
            _buildCounter('Adults', _adults, _incrementAdult, _decrementAdult),
            _buildCounter(
              'Children',
              _children,
              _incrementChild,
              _decrementChild,
            ),
            _buildCounter(
              'Infants',
              _infants,
              _incrementInfant,
              _decrementInfant,
            ),
            const SizedBox(height: 12),
            _buildSectionTitle('Baggage'),
            _buildCounter(
              'Checked bags',
              _checkedBags,
              _incrementChecked,
              _decrementChecked,
            ),
            _buildCounter(
              'Cabin bags',
              _carryOns,
              _incrementCarryOn,
              _decrementCarryOn,
            ),
            const SizedBox(height: 20),
            _buildSummaryFooter(),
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

  Widget _buildSummaryPanel() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _panelColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_formatCityName(_originName, widget.flight.originCode)} → ${_formatCityName(_destinationName, widget.flight.destinationCode)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Adult fare: ${widget.flight.price.toStringAsFixed(2)} €',
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            'Child fare (50%): ${_childFare.toStringAsFixed(2)} €',
            style: const TextStyle(color: Colors.white70),
          ),
          Text(
            'Infant fare (20%): ${_infantFare.toStringAsFixed(2)} €',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            'Passengers: AD $_adults  CH $_children  IN $_infants',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _buildBagStat(
                label: 'Checked bags',
                value: '$_checkedBags × €${_checkedBagPrice.toInt()}',
                icon: Icons.luggage,
              ),
              const SizedBox(width: 8),
              _buildBagStat(
                label: 'Cabin bags',
                value: '$_carryOns × €${_cabinBagPrice.toInt()}',
                icon: Icons.airline_seat_recline_extra,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Bags total: ${_baggageTotal.toStringAsFixed(2)} €',
            style: const TextStyle(color: Colors.lightBlueAccent),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimated total',
                style: TextStyle(color: Colors.white70),
              ),
              Text(
                _priceSummary,
                style: const TextStyle(
                  color: Colors.lightBlueAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54)),
          Text(value, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildCounter(
    String label,
    int value,
    VoidCallback onIncrement,
    VoidCallback onDecrement,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Row(
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.white70,
                ),
                onPressed: onDecrement,
              ),
              const SizedBox(width: 8),
              Text(
                '$value',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.add_circle_outline,
                  color: Colors.white70,
                ),
                onPressed: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ✅ MODIFICAT: ara crida _handleCreateBooking en lloc de només mostrar un SnackBar
  Widget _buildSummaryFooter() {
    return ElevatedButton(
      onPressed: _handleCreateBooking,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.lightBlueAccent,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: const Text('Save passenger info'),
    );
  }

  // ✅ NOVA funció: fa el POST al backend amb BookingService
  Future<void> _handleCreateBooking() async {
    try {
      final authService = AuthService();
      final user = await authService.getUser();
      final userEmail = user?['email'];

      // TODO: substitueix aquest passatger dummy per les dades reals del formulari
      final List<Map<String, dynamic>> passengers = [
        {
          'firstName': user?['firstName'] ?? 'Guest',
          'lastName': user?['lastName'] ?? 'User',
          'documentNumber': '12345678A',
          'documentType': 'ID_CARD',
          'birthDate': '1990-01-01',
          'type': 'ADULT',
        },
      ];

      final booking = await BookingService.createBooking(
        flight: widget.flight,
        adults: _adults,
        children: _children,
        infants: _infants,
        cabinBag: _carryOns,
        checkedBag: _checkedBags,
        passengers: passengers,
        contactEmail: userEmail,
        contactPhone: user?['phone'],
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Booking creat correctament (id: ${booking['id'] ?? 'sense id'})',
          ),
        ),
      );

      // Opcional: navegar a la pantalla de reserves
      // Navigator.pushReplacementNamed(context, '/mybookings');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creant el booking: $e')),
      );
    }
  }

  Widget _buildBagStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, size: 18, color: Colors.white60),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                  Text(
                    value,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _incrementAdult() => setState(() => _adults++);
  void _decrementAdult() {
    if (_adults > 1) setState(() => _adults--);
  }

  void _incrementChild() => setState(() => _children++);
  void _decrementChild() {
    if (_children > 0) setState(() => _children--);
  }

  void _incrementInfant() => setState(() => _infants++);
  void _decrementInfant() {
    if (_infants > 0) setState(() => _infants--);
  }

  void _incrementChecked() => setState(() => _checkedBags++);
  void _decrementChecked() {
    if (_checkedBags > 0) setState(() => _checkedBags--);
  }

  void _incrementCarryOn() => setState(() => _carryOns++);
  void _decrementCarryOn() {
    if (_carryOns > 0) setState(() => _carryOns--);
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

  String _formatCityName(String name, String code) {
    if (name.toLowerCase() == 'unknown' || name.isEmpty || name == code) {
      return code;
    }
    return '$name ($code)';
  }
}

String formatDateOnly(String raw) {
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) return raw;
  return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
}
