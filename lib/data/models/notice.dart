class Notice {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final String timestamp;
  final String department;
  final String targetSemester;
  final String fullContent;
  final String author;
  final String priority;
  final bool isActive;

  Notice({
    required this.id,
    required this.title,
    required this.description,
    this.category = 'General',
    this.imageUrl = '',
    required this.timestamp,
    this.department = '',
    this.targetSemester = '',
    this.fullContent = '',
    this.author = 'Admin',
    this.priority = 'Medium',
    this.isActive = true,
  });

  factory Notice.fromMap(Map<String, dynamic> map) {
    return Notice(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? 'General',
      imageUrl: map['imageUrl'] ?? '',
      timestamp: map['timestamp'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      department: map['department'] ?? '',
      targetSemester: map['targetSemester'] ?? '',
      fullContent: map['fullContent'] ?? '',
      author: map['author'] ?? 'Admin',
      priority: map['priority'] ?? 'Medium',
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'timestamp': timestamp,
      'department': department,
      'targetSemester': targetSemester,
      'fullContent': fullContent,
      'author': author,
      'priority': priority,
      'isActive': isActive,
    };
  }

  String getFormattedDate() {
    try {
      final timestampLong = int.tryParse(timestamp) ?? DateTime.now().millisecondsSinceEpoch;
      final now = DateTime.now().millisecondsSinceEpoch;
      final diff = now - timestampLong;
      final seconds = diff ~/ 1000;
      final minutes = seconds ~/ 60;
      final hours = minutes ~/ 60;
      final days = hours ~/ 24;

      if (days > 7) {
        final date = DateTime.fromMillisecondsSinceEpoch(timestampLong);
        return '${_getMonthName(date.month)} ${date.day}, ${date.year}';
      } else if (days > 0) {
        return '${days} day${days > 1 ? 's' : ''} ago';
      } else if (hours > 0) {
        return '${hours} hour${hours > 1 ? 's' : ''} ago';
      } else if (minutes > 0) {
        return '${minutes} minute${minutes > 1 ? 's' : ''} ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return 'Recent';
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  bool isExpired() {
    try {
      final timestampLong = int.tryParse(timestamp) ?? DateTime.now().millisecondsSinceEpoch;
      final expiryTime = timestampLong + (30 * 24 * 60 * 60 * 1000); // 30 days
      return DateTime.now().millisecondsSinceEpoch > expiryTime;
    } catch (e) {
      return false;
    }
  }
}