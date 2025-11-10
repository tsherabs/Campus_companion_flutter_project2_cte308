import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String studentId;
  final String name;
  final String email;
  final String profileImageUrl;
  final int createdAt;
  final bool isAdmin;
  final String department;
  final String year;
  final String semester;
  final bool admin; // Lowercase to match Firestore
  final String stability;

  User({
    this.id = '',
    this.studentId = '',
    this.name = '',
    this.email = '',
    this.profileImageUrl = '',
    int? createdAt,
    this.isAdmin = false,
    this.department = '',
    this.year = '',
    this.semester = '',
    this.admin = false,
    this.stability = '',
  }) : createdAt = createdAt ?? DateTime.now().millisecondsSinceEpoch;

  // Helper property to maintain consistency
  bool get getIsAdmin => admin || isAdmin;

  // Validation methods
  bool hasCompleteProfile() {
    return department.isNotEmpty && year.isNotEmpty && semester.isNotEmpty;
  }

  String getProfileCompletionStatus() {
    final missingFields = <String>[];
    if (department.isEmpty) missingFields.add('department');
    if (year.isEmpty) missingFields.add('year');
    if (semester.isEmpty) missingFields.add('semester');

    return missingFields.isEmpty
        ? 'Complete'
        : 'Missing: ${missingFields.join(', ')}';
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'name': name,
      'email': email,
      'profileImageUrl': profileImageUrl,
      'createdAt': createdAt,
      'isAdmin': isAdmin,
      'department': department,
      'year': year,
      'semester': semester,
      'admin': admin,
      'stability': stability,
    };
  }

  // Create User from Firestore Document
  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      studentId: data['studentId'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      profileImageUrl: data['profileImageUrl'] ?? '',
      createdAt: data['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      isAdmin: data['isAdmin'] ?? false,
      department: data['department'] ?? '',
      year: data['year'] ?? '',
      semester: data['semester'] ?? '',
      admin: data['admin'] ?? false,
      stability: data['stability'] ?? '',
    );
  }

  // Create User from Map (for other data sources)
  factory User.fromMap(Map<String, dynamic> map, {String? id}) {
    return User(
      id: id ?? map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      profileImageUrl: map['profileImageUrl'] ?? '',
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      isAdmin: map['isAdmin'] ?? false,
      department: map['department'] ?? '',
      year: map['year'] ?? '',
      semester: map['semester'] ?? '',
      admin: map['admin'] ?? false,
      stability: map['stability'] ?? '',
    );
  }

  // Copy with method for immutability
  User copyWith({
    String? id,
    String? studentId,
    String? name,
    String? email,
    String? profileImageUrl,
    int? createdAt,
    bool? isAdmin,
    String? department,
    String? year,
    String? semester,
    bool? admin,
    String? stability,
  }) {
    return User(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      createdAt: createdAt ?? this.createdAt,
      isAdmin: isAdmin ?? this.isAdmin,
      department: department ?? this.department,
      year: year ?? this.year,
      semester: semester ?? this.semester,
      admin: admin ?? this.admin,
      stability: stability ?? this.stability,
    );
  }

  // Equality check
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.studentId == studentId &&
        other.name == name &&
        other.email == email &&
        other.profileImageUrl == profileImageUrl &&
        other.createdAt == createdAt &&
        other.isAdmin == isAdmin &&
        other.department == department &&
        other.year == year &&
        other.semester == semester &&
        other.admin == admin &&
        other.stability == stability;
  }

  @override
  int get hashCode {
    return Object.hash(
      id,
      studentId,
      name,
      email,
      profileImageUrl,
      createdAt,
      isAdmin,
      department,
      year,
      semester,
      admin,
      stability,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, studentId: $studentId, name: $name, email: $email, '
        'department: $department, year: $year, semester: $semester, '
        'isAdmin: $isAdmin, admin: $admin)';
  }
}