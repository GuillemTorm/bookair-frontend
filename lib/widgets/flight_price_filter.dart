import 'package:flutter/material.dart';

class FlightPriceFilter extends StatelessWidget {
  final bool hasFlights;
  final double minPrice;
  final double maxPrice;
  final double? selectedMaxPrice;
  final ValueChanged<double> onPriceChanged;
  final VoidCallback onApply;
  final String emptyMessage;

  const FlightPriceFilter({
    Key? key,
    required this.hasFlights,
    required this.minPrice,
    required this.maxPrice,
    required this.selectedMaxPrice,
    required this.onPriceChanged,
    required this.onApply,
    this.emptyMessage = 'No flights loaded yet, refresh to try again.',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFF1A1F2C),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set your max price',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          if (!hasFlights)
            Text(emptyMessage, style: TextStyle(color: Colors.white54))
          else ...[
            Text(
              'Selected limit: €${_sliderValue.toStringAsFixed(2)}',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 6),
            SliderTheme(
              data: SliderThemeData(
                thumbColor: Color(0xFF1D4ED8),
                activeTrackColor: Color(0xFF3B82F6),
                inactiveTrackColor: Colors.white,
                overlayColor: Color(0x443B82F6),
                valueIndicatorColor: Color(0xFF3B82F6),
                valueIndicatorTextStyle: TextStyle(color: Colors.white),
              ),
              child: Slider(
                value: _sliderValue.clamp(minPrice, maxPrice),
                min: minPrice,
                max: maxPrice,
                divisions: maxPrice > minPrice ? 100 : null,
                label:
                    '€${_sliderValue.clamp(minPrice, maxPrice).toStringAsFixed(0)}',
                onChanged: onPriceChanged,
              ),
            ),
            SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF223E8A),
                  padding: EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onApply,
                child: Text(
                  'Show flights under €${_sliderValue.clamp(minPrice, maxPrice).toStringAsFixed(0)}',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  double get _sliderValue => selectedMaxPrice ?? maxPrice;
}
