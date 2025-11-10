import 'package:go_router/go_router.dart';
import 'package:campus_companion_flutter/presentation/screens/auth/login_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/auth/signup_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/main/main_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/schedule/schedule_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/notice/notice_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/map/map_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/settings/settings_screen.dart';

class AppRouter {
  static GoRouter get router => _router;

  static final _router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => LoginScreen(
          onLoginSuccess: () {
            // Navigate to main screen on successful login
            context.go('/main');
          },
          onNavigateToSignUp: () {
            // Navigate to signup screen
            context.go('/signup');
          },
        ),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => SignUpScreen(
          onSignUpSuccess: () {
            // Navigate to main screen on successful signup
            context.go('/main');
          },
          onBackToLogin: () {
            // Navigate back to login
            context.go('/login');
          },
        ),
      ),
      GoRoute(
        path: '/main',
        name: 'main',
        builder: (context, state) => const MainScreen(),
        routes: [
          GoRoute(
            path: 'dashboard',
            name: 'dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: 'schedule',
            name: 'schedule',
            builder: (context, state) => const ScheduleScreen(),
          ),
          GoRoute(
            path: 'notices',
            name: 'notices',
            builder: (context, state) => const NoticeScreen(),
          ),
          GoRoute(
            path: 'map',
            name: 'map',
            builder: (context, state) => const MapScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
}