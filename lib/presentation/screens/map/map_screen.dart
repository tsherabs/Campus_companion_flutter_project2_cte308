import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_companion_flutter/presentation/providers/map_provider.dart';
import 'package:campus_companion_flutter/presentation/screens/map/widgets/osm_map_widget.dart';
import 'package:campus_companion_flutter/data/models/location.dart' as campus_location; // Add this alias

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapProvider>().fetchLocations();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildLocationCard(campus_location.Location location) {
    Color backgroundColor;
    switch (location.category) {
      case 'Academic':
        backgroundColor = const Color(0xFF4CAF50);
      case 'Accommodation':
        backgroundColor = const Color(0xFF2196F3);
      case 'Food':
        backgroundColor = const Color(0xFFFF9800);
      case 'Sports':
        backgroundColor = const Color(0xFFF44336);
      default:
        backgroundColor = const Color(0xFF9C27B0);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  location.category[0],
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    location.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildListView(MapProvider mapProvider) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => mapProvider.searchLocations(value),
            decoration: InputDecoration(
              labelText: 'Search locations...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: mapProvider.filteredLocations.length,
            itemBuilder: (context, index) {
              final location = mapProvider.filteredLocations[index];
              return _buildLocationCard(location);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMapView(MapProvider mapProvider) {
    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TextField(
            onChanged: (value) => mapProvider.searchLocations(value),
            decoration: InputDecoration(
              labelText: 'Search on map...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: OSMMapWidget(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final mapProvider = context.watch<MapProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Map'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'List View'),
            Tab(icon: Icon(Icons.map), text: 'Map View'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildListView(mapProvider),
          _buildMapView(mapProvider),
        ],
      ),
    );
  }
}