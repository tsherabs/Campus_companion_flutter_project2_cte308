import 'package:campus_companion_flutter/data/models/location.dart';

abstract class LocationRepository {
  Future<List<Location>> getCampusLocations();
}