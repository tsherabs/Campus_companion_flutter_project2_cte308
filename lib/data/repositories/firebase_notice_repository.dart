import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_companion_flutter/data/models/notice.dart';
import 'package:campus_companion_flutter/data/repositories/notice_repository.dart';

class FirebaseNoticeRepository implements NoticeRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<Notice>> getAllNotices() async {
    try {
      final querySnapshot = await _firestore
          .collection('notices')
          .get();

      print('=== FIRESTORE NOTICES DEBUG ===');
      print('Found ${querySnapshot.docs.length} documents');

      for (final doc in querySnapshot.docs) {
        print('Document: ${doc.id}');
        print('Data: ${doc.data()}');
      }

      final notices = querySnapshot.docs.map((doc) {
        final data = doc.data();
        return Notice(
          id: data['id'] ?? doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          category: data['category'] ?? '',
          imageUrl: data['imageUrl'] ?? '',
          timestamp: data['timestamp'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
          department: data['department'] ?? '',
          targetSemester: data['targetSemester'] ?? '', // lowercase 's' to match Firestore
          fullContent: data['fullContent'] ?? '',
          author: data['author'] ?? 'Admin',
          priority: data['priority'] ?? 'Medium',
          isActive: data['isActive'] ?? true,
        );
      }).where((notice) => notice.title.isNotEmpty).toList();

      print('✅ Mapped ${notices.length} valid notices');

      // Use direct timestamp conversion for sorting (same as Kotlin)
      notices.sort((a, b) {
        final aTime = int.tryParse(a.timestamp) ?? 0;
        final bTime = int.tryParse(b.timestamp) ?? 0;
        return bTime.compareTo(aTime); // Descending order
      });

      return notices;
    } catch (e) {
      print('❌ Error loading notices: ${e.toString()}');
      return [];
    }
  }

  @override
  Future<bool> createNotice(Notice notice) async {
    try {
      print('=== CREATING NOTICE ===');
      print('Notice data: $notice');

      // Use EXACT field names that match your Firestore collection (same as Kotlin)
      final noticeData = {
        'id': notice.id,
        'title': notice.title,
        'description': notice.description,
        'category': notice.category,
        'imageUrl': notice.imageUrl,
        'timestamp': notice.timestamp,
        'department': notice.department,
        'targetSemester': notice.targetSemester, // lowercase 's' to match Firestore
        'fullContent': notice.fullContent,
        'author': notice.author,
        'priority': notice.priority,
        'isActive': notice.isActive,
      };

      print('=== NOTICE DATA BEING SENT TO FIRESTORE ===');
      print(noticeData);

      await _firestore
          .collection('notices')
          .doc(notice.id)
          .set(noticeData);

      print('✅ Notice created successfully in Firestore');
      print('✅ Document ID: ${notice.id}');

      return true;
    } catch (e) {
      print('❌ Error creating notice: ${e.toString()}');
      return false;
    }
  }

  @override
  Future<bool> deleteNotice(String noticeId) async {
    try {
      await _firestore
          .collection('notices')
          .doc(noticeId)
          .delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> testFirestoreConnection() async {
    try {
      final testData = {
        'testField': 'testValue',
        'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
      };

      await _firestore
          .collection('test')
          .doc('connection_test')
          .set(testData);

      print('✅ Firestore connection test: SUCCESS');
      return true;
    } catch (e) {
      print('❌ Firestore connection test: FAILED - ${e.toString()}');
      return false;
    }
  }
}