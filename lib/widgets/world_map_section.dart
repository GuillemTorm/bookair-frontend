import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../screens/flight_promotions_booking_page.dart';

class MapCity {
  final String name;
  final String code;
  final LatLng coordinates;

  const MapCity({
    required this.name,
    required this.code,
    required this.coordinates,
  });
}

class WorldMapSection extends StatelessWidget {
  const WorldMapSection({Key? key}) : super(key: key);

  static const List<MapCity> cities = [
    MapCity(name: 'London', code: 'LHR', coordinates: LatLng(51.5074, -0.1278)),
    MapCity(name: 'Paris', code: 'CDG', coordinates: LatLng(48.8566, 2.3522)),
    MapCity(name: 'New York', code: 'JFK', coordinates: LatLng(40.7128, -74.0060)),
    MapCity(name: 'Tokyo', code: 'HND', coordinates: LatLng(35.6762, 139.6503)),
    MapCity(name: 'Dubai', code: 'DXB', coordinates: LatLng(25.2048, 55.2708)),
    MapCity(name: 'Singapore', code: 'SIN', coordinates: LatLng(1.3521, 103.8198)),
    MapCity(name: 'Sydney', code: 'SYD', coordinates: LatLng(-33.8688, 151.2093)),
    MapCity(name: 'Los Angeles', code: 'LAX', coordinates: LatLng(34.0522, -118.2437)),
    MapCity(name: 'Rome', code: 'FCO', coordinates: LatLng(41.9028, 12.4964)),
    MapCity(name: 'Berlin', code: 'BER', coordinates: LatLng(52.5200, 13.4050)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Explore by Map',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          height: 300,
          margin: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          clipBehavior: Clip.antiAlias,
          child: FlutterMap(
            options: MapOptions(
              initialCenter: LatLng(20.0, 0.0), // Center of the world (roughly)
              initialZoom: 1.5,
              minZoom: 1.0,
              maxZoom: 10.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.bookair.frontend',
                // Dark mode filter for map tiles
                tileBuilder: (context, widget, tile) {
                  return ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.grey,
                      BlendMode.saturation,
                    ),
                    child: ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        -1, 0, 0, 0, 255,
                        0, -1, 0, 0, 255,
                        0, 0, -1, 0, 255,
                        0, 0, 0, 1, 0,
                      ]),
                      child: widget,
                    ),
                  );
                },
              ),
              MarkerLayer(
                markers: [
                  // Home Marker (Barcelona)
                  Marker(
                    point: LatLng(41.3851, 2.1734),
                    width: 80,
                    height: 80,
                    child: Column(
                      children: [
                        Icon(
                          Icons.my_location,
                          color: Colors.redAccent,
                          size: 30,
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'You are here',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Destination Markers
                  ...cities.map((city) {
                    return Marker(
                      point: city.coordinates,
                      width: 80,
                      height: 80,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => FlightPromotionsBookingPage(
                                fromCode: 'BCN',
                                fromName: 'Barcelona',
                                toCode: city.code,
                                toName: city.name,
                                departureDate: null, // Optional date
                                adults: 1,
                                children: 0,
                                infants: 0,
                                flightClass: 'Economy',
                                tripType: 'roundtrip',
                                cabinBag: 0,
                                checkedBag: 0,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.blueAccent,
                              size: 30,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                city.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
