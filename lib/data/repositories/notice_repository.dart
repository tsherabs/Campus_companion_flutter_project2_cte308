import 'package:campus_companion_flutter/data/models/notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getAllNotices();
  Future<bool> createNotice(Notice notice);
  Future<bool> deleteNotice(String noticeId);
  Future<bool> testFirestoreConnection();
}