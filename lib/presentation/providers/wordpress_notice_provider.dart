import 'package:flutter/foundation.dart';
import 'package:campus_companion_flutter/data/models/wordpress_notice.dart';
import 'package:campus_companion_flutter/data/services/wordpress_service.dart';

class WordPressNoticeProvider with ChangeNotifier {
  final WordPressService _wordPressService;
  List<WordPressNotice> _notices = [];
  List<WordPressNotice> _previousNotices = [];

  WordPressNoticeProvider({required WordPressService wordPressService})
      : _wordPressService = wordPressService;

  List<WordPressNotice> get notices => _notices;
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  String? _error;
  String? get error => _error;

  String _selectedCategory = 'All';
  String get selectedCategory => _selectedCategory;

  List<String> _categories = ['All', 'Academic', 'Event', 'Important', 'General'];
  List<String> get categories => _categories;

  List<WordPressNotice> get noticesWithImages =>
      _notices.where((notice) => notice.featuredImageUrl != null && notice.featuredImageUrl!.isNotEmpty).toList();

  bool get hasNoticesWithImages => noticesWithImages.isNotEmpty;

  Future<void> fetchNotices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      print('🔄 Fetching notices from WordPress...');
      List<WordPressNotice> newNotices = await _wordPressService.getNotices();

      // Check for new notices
      _checkForNewNotices(newNotices);

      _notices = newNotices;

      print('✅ Successfully fetched ${_notices.length} notices');

      final noticesWithImagesCount = noticesWithImages.length;
      print('🖼️ Notices with images: $noticesWithImagesCount/${_notices.length}');

      if (noticesWithImagesCount > 0) {
        print('🎉 Images available for carousel!');
      } else {
        print('ℹ️ No images found in notices');
      }
    } catch (e) {
      _error = e.toString();
      print('❌ Error fetching notices: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check for new notices (without notifications)
  void _checkForNewNotices(List<WordPressNotice> newNotices) {
    if (_previousNotices.isEmpty) {
      _previousNotices = newNotices;
      return;
    }

    // Find new notices (not in previous list)
    List<WordPressNotice> newPosts = newNotices.where((newNotice) =>
    !_previousNotices.any((oldNotice) => oldNotice.id == newNotice.id)
    ).toList();

    // Log new posts (without notifications)
    for (var newPost in newPosts) {
      print('🎉 New notice detected: ${newPost.title}');
    }

    _previousNotices = newNotices;
  }

  // Manual refresh (without notifications)
  Future<void> refreshNotices() async {
    await fetchNotices();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  List<WordPressNotice> getFilteredNotices() {
    if (_selectedCategory == 'All') {
      return _notices;
    } else {
      return _notices.where((notice) => notice.title.toLowerCase().contains(_selectedCategory.toLowerCase())).toList();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}