import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_companion_flutter/data/models/location.dart';
import 'package:campus_companion_flutter/data/repositories/location_repository.dart';

class FirebaseLocationRepository implements LocationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<Location>> getCampusLocations() async {
    try {
      print('=== FIRESTORE QUERY ===');
      print('Querying "locations" collection...');

      final querySnapshot = await _firestore.collection('locations').get();
      print('✅ Firestore query successful, found ${querySnapshot.docs.length} documents');

      for (final doc in querySnapshot.docs) {
        print('📄 Document: ${doc.id}');
        print('   Data: ${doc.data()}');
      }

      final locations = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Location(
          id: doc.id,
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          latitude: (data['latitude'] ?? 0.0).toDouble(),
          longitude: (data['longitude'] ?? 0.0).toDouble(),
          category: data['category'] ?? 'General',
          imageUrl: data['imageUrl'] ?? '',
        );
      }).where((location) => location.id.isNotEmpty).toList();

      print('✅ Mapped ${locations.length} valid locations');
      return locations;
    } catch (e) {
      print('❌ Firestore error: ${e.toString()}');
      return [];
    }
  }
}