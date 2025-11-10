import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_companion_flutter/data/models/schedule.dart';
import 'package:campus_companion_flutter/data/repositories/schedule_repository.dart';

class FirebaseScheduleRepository implements ScheduleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<Schedule>> getSchedulesByDepartmentAndYear({
    required String department,
    required String year,
    required String semester,
  }) async {
    try {
      print('=== FIRESTORE QUERY DEBUG ===');
      print('Querying for: Department="$department", Year="$year", Semester="$semester"');

      // Normalize the input values
      final normalizedDept = department.trim();
      final normalizedYear = year.trim();
      final normalizedSemester = semester.trim();

      final querySnapshot = await _firestore
          .collection('schedules')
          .where('department', isEqualTo: normalizedDept)
          .where('year', isEqualTo: normalizedYear)
          .where('semester', isEqualTo: normalizedSemester)
          .get();

      print('Query successful! Found ${querySnapshot.docs.length} documents');

      List<Schedule> schedules;
      if (querySnapshot.docs.isEmpty) {
        print('No exact matches found, trying case-insensitive search...');
        schedules = await _getAllSchedulesAndFilter(department, year, semester);
      } else {
        schedules = querySnapshot.docs.map((doc) {
          final data = doc.data();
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
          );
        }).where((schedule) => schedule.id.isNotEmpty).toList();
      }

      print('Final schedules count: ${schedules.length}');
      for (final schedule in schedules) {
        print(' - ${schedule.courseCode}: ${schedule.department} | ${schedule.year} | ${schedule.semester}');
      }
      print('=== END DEBUG ===');

      return schedules;
    } catch (e) {
      print('=== FIRESTORE ERROR ===');
      print('Error: ${e.toString()}');
      print('=== END ERROR ===');
      return [];
    }
  }

  Future<List<Schedule>> _getAllSchedulesAndFilter(
      String department,
      String year,
      String semester
      ) async {
    final allSchedules = await getAllSchedules();
    return allSchedules.where((schedule) =>
    schedule.department.toLowerCase() == department.toLowerCase() &&
        schedule.year.toLowerCase() == year.toLowerCase() &&
        schedule.semester.toLowerCase() == semester.toLowerCase()
    ).toList();
  }

  @override
  Future<List<Schedule>> getAllSchedules() async {
    try {
      print('=== GETTING ALL SCHEDULES ===');
      final querySnapshot = await _firestore.collection('schedules').get();
      print('Found ${querySnapshot.docs.length} total schedules');

      final schedules = querySnapshot.docs.map((doc) {
        final data = doc.data();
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
        );
      }).where((schedule) => schedule.id.isNotEmpty).toList();

      print('Total valid schedules: ${schedules.length}');
      for (final schedule in schedules) {
        print(' - ${schedule.courseCode}: ${schedule.department} | ${schedule.year} | ${schedule.semester}');
      }
      return schedules;
    } catch (e) {
      print('Error getting all schedules: ${e.toString()}');
      return [];
    }
  }

  // Debug function to check all data in Firestore
  @override
  Future<List<Schedule>> debugFirestoreData() async {
    try {
      print('=== FIRESTORE DATA DEBUG ===');
      final allSchedules = await getAllSchedules();
      print('Total schedules in database: ${allSchedules.length}');

      for (final schedule in allSchedules) {
        print('Schedule: ${schedule.courseCode} (${schedule.courseName})');
        print('  - Department: "${schedule.department}"');
        print('  - Year: "${schedule.year}"');
        print('  - Semester: "${schedule.semester}"');
        print('  - Day: ${schedule.dayOfWeek}');
        print('  - ID: ${schedule.id}');
      }

      // Group by department, year, semester for analysis
      final grouped = <String, List<Schedule>>{};
      for (final schedule in allSchedules) {
        final key = '${schedule.department}-${schedule.year}-${schedule.semester}';
        grouped.putIfAbsent(key, () => []).add(schedule);
      }

      print('=== GROUPED DATA ===');
      grouped.forEach((key, schedules) {
        print('$key: ${schedules.length} schedules');
      });
      print('=== END DEBUG ===');

      return allSchedules;
    } catch (e) {
      print('Debug error: ${e.toString()}');
      return [];
    }
  }
}