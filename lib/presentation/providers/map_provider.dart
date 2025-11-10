import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:campus_companion_flutter/data/models/location.dart' as campus_location;
import 'package:campus_companion_flutter/data/repositories/location_repository.dart';

class MapProvider with ChangeNotifier {
  final LocationRepository _locationRepository;

  MapProvider({required LocationRepository locationRepository})
      : _locationRepository = locationRepository;

  List<campus_location.Location> _locations = [];
  List<campus_location.Location> get locations => _locations;

  List<campus_location.Location> _filteredLocations = [];
  List<campus_location.Location> get filteredLocations => _filteredLocations;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  LatLng? _currentLocation;
  LatLng? get currentLocation => _currentLocation;

  campus_location.Location? _selectedLocation;
  campus_location.Location? get selectedLocation => _selectedLocation;

  // Add this method to your Location class if not already present
  LatLng getLatLng(campus_location.Location location) {
    return LatLng(location.latitude, location.longitude);
  }

  Future<void> fetchLocations() async {
    _isLoading = true;
    notifyListeners();

    try {
      _locations = await _locationRepository.getCampusLocations();
      _filteredLocations = _locations;
    } catch (e) {
      // Use sample data if Firestore fails
      _locations = _getSampleCSTLocations();
      _filteredLocations = _locations;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchLocations(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredLocations = _locations;
    } else {
      _filteredLocations = _locations.where((location) {
        return location.name.toLowerCase().contains(query.toLowerCase()) ||
            location.description.toLowerCase().contains(query.toLowerCase()) ||
            location.category.toLowerCase().contains(query.toLowerCase());
      }).toList();
    }
    notifyListeners();
  }

  void setSelectedLocation(campus_location.Location? location) {
    _selectedLocation = location;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _filteredLocations = _locations;
    notifyListeners();
  }

  List<campus_location.Location> _getSampleCSTLocations() {
    return [
      campus_location.Location(
        id: 'rk_hostel',
        name: 'RK Hostel',
        description: 'Student accommodation',
        latitude: 26.8512,
        longitude: 89.3823,
        category: 'Accommodation',
      ),
      campus_location.Location(
        id: 'it_building',
        name: 'IT Building',
        description: 'Information Technology Department',
        latitude: 26.8515,
        longitude: 89.3825,
        category: 'Academic',
      ),
    ];
  }
}