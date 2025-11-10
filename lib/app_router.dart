import 'package:go_router/go_router.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/main/main_screen.dart';

class AppRouter {
  late final GoRouter router = GoRouter(
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => LoginScreen(
          onLoginSuccess: () => context.go('/'),
          onNavigateToSignUp: () => context.go('/signup'),
        ),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const MainScreen(),
      ),
    ],
    redirect: (context, state) {
      // We'll add proper auth redirection later
      return null;
    },
  );
}