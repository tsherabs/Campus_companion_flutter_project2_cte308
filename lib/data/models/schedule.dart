import 'package:cloud_firestore/cloud_firestore.dart';
import 'user.dart'; // Import the User model we created

class Schedule {
  final String id;
  final String courseCode;
  final String courseName;
  final String instructor;
  final String time;
  final String location;
  final String dayOfWeek;
  final String color;
  final String department;
  final String year;
  final String semester;
  final String userId;
  final int credits;
  final String duration;
  final bool isActive;

  Schedule({
    this.id = '',
    this.courseCode = '',
    this.courseName = '',
    this.instructor = '',
    this.time = '',
    this.location = '',
    this.dayOfWeek = '',
    this.color = '#2196F3',
    this.department = '',
    this.year = '',
    this.semester = '',
    this.userId = '',
    this.credits = 3,
    this.duration = '1 hour',
    this.isActive = true,
  });

  // ✅ EXACT SAME LOGIC as your Kotlin version
  bool isValid() {
    return id.isNotEmpty &&
        courseCode.isNotEmpty &&
        courseName.isNotEmpty &&
        dayOfWeek.isNotEmpty &&
        time.isNotEmpty;
  }

  String getTimeRange() {
    return duration.isNotEmpty ? '$time ($duration)' : time;
  }

  bool matchesUser(User? user) {
    if (user == null) return false;
    return department.toLowerCase() == user.department.toLowerCase() &&
        year.toLowerCase() == user.year.toLowerCase() &&
        semester.toLowerCase() == user.semester.toLowerCase();
  }

  // 🔽 FLUTTER-SPECIFIC BOILERPLATE (not in your Kotlin version)

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'courseCode': courseCode,
      'courseName': courseName,
      'instructor': instructor,
      'time': time,
      'location': location,
      'dayOfWeek': dayOfWeek,
      'color': color,
      'department': department,
      'year': year,
      'semester': semester,
      'userId': userId,
      'credits': credits,
      'duration': duration,
      'isActive': isActive,
    };
  }

  // Create from Firestore
  factory Schedule.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Schedule(
      id: doc.id,
      courseCode: data['courseCode'] ?? '',
      courseName: data['courseName'] ?? '',
      instructor: data['instructor'] ?? '',
      time: data['time'] ?? '',
      location: data['location'] ?? '',
      dayOfWeek: data['dayOfWeek'] ?? '',
      color: data['color'] ?? '#2196F3',
      department: data['department'] ?? '',
      year: data['year'] ?? '',
      semester: data['semester'] ?? '',
      userId: data['userId'] ?? '',
      credits: data['credits'] ?? 3,
      duration: data['duration'] ?? '1 hour',
      isActive: data['isActive'] ?? true,
    );
  }

  // Copy with method
  Schedule copyWith({
    String? id,
    String? courseCode,
    String? courseName,
    String? instructor,
    String? time,
    String? location,
    String? dayOfWeek,
    String? color,
    String? department,
    String? year,
    String? semester,
    String? userId,
    int? credits,
    String? duration,
    bool? isActive,
  }) {
    return Schedule(
      id: id ?? this.id,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      instructor: instructor ?? this.instructor,
      time: time ?? this.time,
      location: location ?? this.location,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      color: color ?? this.color,
      department: department ?? this.department,
      year: year ?? this.year,
      semester: semester ?? this.semester,
      userId: userId ?? this.userId,
      credits: credits ?? this.credits,
      duration: duration ?? this.duration,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Schedule && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}