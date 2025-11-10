class Location {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final String category;
  final String imageUrl;

  Location({
    this.id = '',
    this.name = '',
    this.description = '',
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.category = '',
    this.imageUrl = '',
  });

  // 🔽 FLUTTER-SPECIFIC BOILERPLATE

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'category': category,
      'imageUrl': imageUrl,
    };
  }

  // Create from Firestore
  factory Location.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Location(
      id: data['id'] ?? documentId,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0.0,
      category: data['category'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
    );
  }

  // Copy with method
  Location copyWith({
    String? id,
    String? name,
    String? description,
    double? latitude,
    double? longitude,
    String? category,
    String? imageUrl,
  }) {
    return Location(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Location && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'Location(id: $id, name: $name, lat: $latitude, lng: $longitude)';
  }
}