import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:campus_companion_flutter/data/models/user.dart' as app_user;
import 'package:campus_companion_flutter/data/repositories/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<app_user.User?> signIn(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        return await getUserData(userCredential.user!.uid);
      }
      return null;
    } catch (e) {
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  @override
  Future<app_user.User> signUp({
    required String email,
    required String password,
    required String studentId,
    required String fullName,
    required String department,
    required String year,
    required String semester,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception('User creation failed');
      }

      // Update profile with display name
      await firebaseUser.updateDisplayName(fullName);

      final userData = app_user.User(
        id: firebaseUser.uid,
        studentId: studentId.trim(),
        name: fullName.trim(),
        email: email.trim(),
        department: department.trim(),
        year: year.trim(),
        semester: semester.trim(),
        isAdmin: false,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      );

      // Save to Firestore
      await _firestore.collection('users').doc(firebaseUser.uid).set(userData.toMap());

      return userData;
    } catch (e) {
      throw Exception('Sign up failed: ${e.toString()}');
    }
  }

  @override
  Future<app_user.User> getUserData(String userId) async {
    try {
      final document = await _firestore.collection('users').doc(userId).get();
      if (!document.exists) {
        throw Exception('User data not found');
      }
      return app_user.User.fromMap(document.data()!);
    } catch (e) {
      throw Exception('Failed to get user data: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
  }

  @override
  Future<app_user.User?> getCurrentUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      try {
        return await getUserData(firebaseUser.uid);
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Stream<app_user.User?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((firebaseUser) async {
      if (firebaseUser == null) return null;
      try {
        return await getUserData(firebaseUser.uid);
      } catch (e) {
        return null;
      }
    });
  }

  @override
  Future<app_user.User> refreshUserData(String uid) async {
    return await getUserData(uid);
  }
}