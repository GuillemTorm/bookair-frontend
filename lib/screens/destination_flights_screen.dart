import 'package:flutter/material.dart';
import '../services/flight_promotions_service.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/flight_promotion_card.dart';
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
      final allFlights = await fetchFlightPromotions(query: normalizedCode);
      _flights = allFlights.where((flight) {
        final origin = flight.originCode.toUpperCase();
        final destination = flight.destinationCode.toUpperCase();
        return origin == normalizedCode || destination == normalizedCode;
      }).toList();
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
              child: Row(),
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
