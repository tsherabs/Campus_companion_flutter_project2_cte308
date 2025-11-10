import 'package:flutter/foundation.dart';
import 'package:campus_companion_flutter/data/models/user.dart';
import 'package:campus_companion_flutter/data/models/auth_state.dart';
import 'package:campus_companion_flutter/data/repositories/auth_repository.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository _authRepository;

  AuthProvider({required AuthRepository authRepository})
      : _authRepository = authRepository {
    // Listen to auth state changes
    _authRepository.authStateChanges.listen((user) {
      _authState = AuthState(
        isAuthenticated: user != null,
        user: user,
        isLoading: false,
        error: null,
      );
      notifyListeners();
    });
  }

  AuthState _authState = AuthState();
  AuthState get authState => _authState;

  User? get currentUser => _authState.user;
  bool get isAuthenticated => _authState.isAuthenticated;
  bool get isLoading => _authState.isLoading;
  String? get error => _authState.error;

  Future<void> checkAuthState() async {
    _authState = _authState.copyWith(isLoading: true);
    notifyListeners();

    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        _authState = AuthState(
          isAuthenticated: true,
          user: user,
          isLoading: false,
          error: null,
        );
      } else {
        _authState = AuthState(
          isAuthenticated: false,
          user: null,
          isLoading: false,
          error: null,
        );
      }
    } catch (e) {
      _authState = AuthState(
        isAuthenticated: false,
        user: null,
        isLoading: false,
        error: e.toString(),
      );
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    _authState = _authState.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final user = await _authRepository.signIn(email, password);
      if (user != null) {
        _authState = AuthState(
          isAuthenticated: true,
          user: user,
          isLoading: false,
          error: null,
        );
      } else {
        _authState = _authState.copyWith(
          isLoading: false,
          error: 'Sign in failed',
        );
      }
    } catch (e) {
      _authState = _authState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
    notifyListeners();
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String studentId,
    required String fullName,
    required String department,
    required String year,
    required String semester,
  }) async {
    _authState = _authState.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final user = await _authRepository.signUp(
        email: email,
        password: password,
        studentId: studentId,
        fullName: fullName,
        department: department,
        year: year,
        semester: semester,
      );

      _authState = AuthState(
        isAuthenticated: true,
        user: user,
        isLoading: false,
        error: null,
      );
    } catch (e) {
      _authState = _authState.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _authRepository.signOut();
      // The authStateChanges listener will automatically update the state
      // when Firebase auth state changes
    } catch (e) {
      _authState = _authState.copyWith(error: e.toString());
      notifyListeners();
    }
  }

  void clearError() {
    _authState = _authState.copyWith(error: null);
    notifyListeners();
  }
}