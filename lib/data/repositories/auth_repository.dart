import 'package:campus_companion_flutter/data/models/user.dart';

abstract class AuthRepository {
  Stream<User?> get authStateChanges;
  Future<User?> getCurrentUser();
  Future<User> getUserData(String uid);
  Future<void> signOut();
  Future<User> refreshUserData(String uid);

  Future<User?> signIn(String email, String password);
  Future<User> signUp({
    required String email,
    required String password,
    required String studentId,
    required String fullName,
    required String department,
    required String year,
    required String semester,
  });
}