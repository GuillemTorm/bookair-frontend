import 'package:flutter/material.dart';
import '../services/flight_promotions_service.dart';
import '../services/airport_search_service.dart';

class FlightPromotionCard extends StatefulWidget {
  final FlightPromotion flight;
  final VoidCallback? onTap;

  const FlightPromotionCard({Key? key, required this.flight, this.onTap})
      : super(key: key);

  @override
  State<FlightPromotionCard> createState() => _FlightPromotionCardState();
}

class _FlightPromotionCardState extends State<FlightPromotionCard> {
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
      // Keep codes if fetch fails
      print('Error fetching city names: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF11182F),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_formatCityName(_originName, widget.flight.originCode)} → ${_formatCityName(_destinationName, widget.flight.destinationCode)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.flight.price.toStringAsFixed(2)} €',
                    style: const TextStyle(
                      color: Colors.lightBlueAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const SizedBox(height: 4),
              Text(
                '${widget.flight.airline}',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.flight_takeoff,
                    size: 16,
                    color: Colors.white38,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Departs: ${_formatDateOnly(widget.flight.departureTime)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.flight_land,
                    size: 16,
                    color: Colors.white38,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Arrives: ${_formatDateOnly(widget.flight.arrivalTime)}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCityName(String name, String code) {
    if (name.toLowerCase() == 'unknown' || name.isEmpty || name == code) {
      return code;
    }
    return '$name ($code)';
  }

  String _formatDateOnly(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year}';
  }
}
