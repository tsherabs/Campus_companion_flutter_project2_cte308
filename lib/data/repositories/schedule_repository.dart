import 'package:campus_companion_flutter/data/models/schedule.dart';

abstract class ScheduleRepository {
  Future<List<Schedule>> getAllSchedules();
  Future<List<Schedule>> getSchedulesByDepartmentAndYear({
    required String department,
    required String year,
    required String semester,
  });
  Future<List<Schedule>> debugFirestoreData();
}