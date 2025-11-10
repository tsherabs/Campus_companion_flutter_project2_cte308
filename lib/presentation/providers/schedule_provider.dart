import 'package:flutter/foundation.dart';
import 'package:campus_companion_flutter/data/models/schedule.dart';
import 'package:campus_companion_flutter/data/models/user.dart';
import 'package:campus_companion_flutter/data/repositories/schedule_repository.dart';

class ScheduleProvider with ChangeNotifier {
  final ScheduleRepository _scheduleRepository;
  List<Schedule> _schedules = [];
  List<Schedule> _previousSchedules = [];
  String? _currentUserId; // Track current user ID

  ScheduleProvider({required ScheduleRepository scheduleRepository})
      : _scheduleRepository = scheduleRepository;

  List<Schedule> get schedules => _schedules;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _error;
  String? get error => _error;

  Future<void> fetchUserSchedule(User? user) async {
    if (user == null) {
      _error = "User information not available";
      notifyListeners();
      return;
    }

    // Check if we're already fetching for this user
    if (_currentUserId == user.id && _schedules.isNotEmpty) {
      print('=== SCHEDULE PROVIDER: Already have schedules for user ${user.id} ===');
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      List<Schedule> newSchedules;

      if (user.department.isEmpty || user.year.isEmpty || user.semester.isEmpty) {
        _error = "User profile incomplete. Please update your department, year, and semester.";
        newSchedules = await _scheduleRepository.getAllSchedules();
      } else {
        print('=== SCHEDULE PROVIDER: Fetching schedules for ${user.department}, ${user.year}, ${user.semester} ===');
        newSchedules = await _scheduleRepository.getSchedulesByDepartmentAndYear(
          department: user.department,
          year: user.year,
          semester: user.semester,
        );
      }

      // Update current user ID
      _currentUserId = user.id;

      // Check for schedule changes
      _checkForScheduleChanges(newSchedules);

      _schedules = newSchedules;

      print('=== SCHEDULE PROVIDER: Successfully loaded ${_schedules.length} schedules for user ${user.id} ===');
      print('=== SCHEDULE PROVIDER: User details - Department: ${user.department}, Year: ${user.year}, Semester: ${user.semester} ===');

    } catch (e) {
      _error = "Failed to load schedules: ${e.toString()}";
      _schedules = [];
      _currentUserId = null; // Reset on error
      print('=== SCHEDULE PROVIDER: Error loading schedules: $e ===');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear all schedule data (call this on logout)
  void clearScheduleData() {
    print('=== SCHEDULE PROVIDER: Clearing all schedule data ===');
    _schedules = [];
    _previousSchedules = [];
    _currentUserId = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  // Check for schedule changes (without notifications)
  void _checkForScheduleChanges(List<Schedule> newSchedules) {
    if (_previousSchedules.isEmpty) {
      _previousSchedules = newSchedules;
      return;
    }

    // Find new schedule items
    List<Schedule> newItems = newSchedules.where((newSchedule) =>
    !_previousSchedules.any((oldSchedule) => oldSchedule.id == newSchedule.id)
    ).toList();

    // Log new schedule items (without notifications)
    for (var newItem in newItems) {
      print('📅 New schedule item detected: ${newItem.courseName}');
    }

    _previousSchedules = newSchedules;
  }

  // Manual refresh (without notifications)
  Future<void> refreshSchedule(User? user) async {
    // Clear current data to force refresh
    _currentUserId = null;
    await fetchUserSchedule(user);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}