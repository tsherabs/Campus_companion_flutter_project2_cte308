import 'package:flutter/foundation.dart';
import 'package:campus_companion_flutter/data/models/notice.dart';
import 'package:campus_companion_flutter/data/repositories/notice_repository.dart';

class NoticeProvider with ChangeNotifier {
  final NoticeRepository _noticeRepository;

  NoticeProvider({required NoticeRepository noticeRepository})
      : _noticeRepository = noticeRepository;

  List<Notice> _notices = [];
  List<Notice> get notices => _notices;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  Future<void> fetchNotices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _notices = await _noticeRepository.getAllNotices();
    } catch (e) {
      _error = "Failed to load notices: ${e.toString()}";
      _notices = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<Notice> getFilteredNotices() {
    if (_selectedCategory == 'All') {
      return _notices;
    } else {
      return _notices.where((notice) => notice.category == _selectedCategory).toList();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}