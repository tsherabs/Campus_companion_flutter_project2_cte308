import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:campus_companion_flutter/presentation/providers/map_provider.dart';
import 'package:campus_companion_flutter/data/models/location.dart' as campus_location;

class OSMMapWidget extends StatefulWidget {
  const OSMMapWidget({Key? key}) : super(key: key);

  @override
  State<OSMMapWidget> createState() => _OSMMapWidgetState();
}

class _OSMMapWidgetState extends State<OSMMapWidget> {
  final MapController _mapController = MapController();
  LatLng? _currentUserLocation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      setState(() {
        _currentUserLocation = LatLng(position.latitude, position.longitude);
      });
    } catch (e) {
      print('Error getting current location: $e');
    }
  }

  Marker _buildLocationMarker(campus_location.Location location, MapProvider mapProvider) {
    Color markerColor;
    switch (location.category) {
      case 'Academic':
        markerColor = const Color(0xFF4CAF50);
      case 'Accommodation':
        markerColor = const Color(0xFF2196F3);
      case 'Food':
        markerColor = const Color(0xFFFF9800);
      case 'Sports':
        markerColor = const Color(0xFFF44336);
      default:
        markerColor = const Color(0xFF9C27B0);
    }

    return Marker(
      point: LatLng(location.latitude, location.longitude),
      width: 40.0,
      height: 40.0,
      child: GestureDetector(
        onTap: () {
          mapProvider.setSelectedLocation(location);
          _showLocationBottomSheet(context, location);
        },
        child: Container(
          decoration: BoxDecoration(
            color: markerColor,
            shape: BoxShape.circle,
            border: const Border.fromBorderSide(
              BorderSide(
                color: Colors.white,
                width: 2.0,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              location.name[0],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Marker _buildUserLocationMarker() {
    return Marker(
      point: _currentUserLocation!,
      width: 30.0,
      height: 30.0,
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.fromBorderSide(
            BorderSide(
              color: Colors.white,
              width: 2.0,
            ),
          ),
        ),
        child: const Icon(
          Icons.person,
          color: Colors.white,
          size: 16,
        ),
      ),
    );
  }

  void _showLocationBottomSheet(BuildContext context, campus_location.Location location) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                location.description,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Chip(
                label: Text(
                  location.category,
                  style: const TextStyle(color: Colors.white),
                ),
                backgroundColor: _getCategoryColor(location.category),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.directions),
                      label: const Text('Get Directions'),
                      onPressed: () {
                        _openDirections(location);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Academic':
        return const Color(0xFF4CAF50);
      case 'Accommodation':
        return const Color(0xFF2196F3);
      case 'Food':
        return const Color(0xFFFF9800);
      case 'Sports':
        return const Color(0xFFF44336);
      default:
        return const Color(0xFF9C27B0);
    }
  }

  void _openDirections(campus_location.Location location) {
    final lat = location.latitude;
    final lng = location.longitude;

    // For Google Maps
    final googleMapsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';

    // For Apple Maps (will automatically handle on iOS)
    final appleMapsUrl = 'https://maps.apple.com/?daddr=$lat,$lng';

    // You can use url_launcher package to open these URLs
    // For now, we'll just print them
    print('Directions URL - Google: $googleMapsUrl');
    print('Directions URL - Apple: $appleMapsUrl');

    // TODO: Add url_launcher implementation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening directions to ${location.name}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = context.watch<MapProvider>();

    if (mapProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final centerPoint = _currentUserLocation ??
        (mapProvider.filteredLocations.isNotEmpty
            ? LatLng(
          mapProvider.filteredLocations.first.latitude,
          mapProvider.filteredLocations.first.longitude,
        )
            : const LatLng(26.8512, 89.3823)); // Default to CST coordinates

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: centerPoint,
        initialZoom: 16.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.campus_companion_flutter',
        ),
        MarkerLayer(
          markers: [
            ...mapProvider.filteredLocations.map<campus_location.Location>(
                  (location) => location,
            ).map(
                  (location) => _buildLocationMarker(location, mapProvider),
            ),
            if (_currentUserLocation != null) _buildUserLocationMarker(),
          ],
        ),
      ],
    );
  }
}