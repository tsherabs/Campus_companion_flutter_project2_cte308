import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:campus_companion_flutter/presentation/providers/auth_provider.dart';
import 'package:campus_companion_flutter/presentation/providers/schedule_provider.dart';
import 'package:campus_companion_flutter/presentation/providers/map_provider.dart';
import 'package:campus_companion_flutter/data/repositories/auth_repository.dart';
import 'package:campus_companion_flutter/data/repositories/firebase_auth_repository.dart';
import 'package:campus_companion_flutter/data/repositories/firebase_schedule_repository.dart';
import 'package:campus_companion_flutter/data/repositories/firebase_location_repository.dart';
import 'package:campus_companion_flutter/core/themes/app_theme.dart';
import 'package:campus_companion_flutter/data/services/wordpress_service.dart';
import 'package:campus_companion_flutter/presentation/providers/wordpress_notice_provider.dart';
import 'package:campus_companion_flutter/presentation/screens/auth/login_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/main/main_screen.dart';
import 'package:campus_companion_flutter/core/themes/colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthRepository>(
          create: (_) => FirebaseAuthRepository(),
        ),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(
            authRepository: context.read<AuthRepository>(),
          ),
        ),
        Provider<FirebaseScheduleRepository>(
          create: (_) => FirebaseScheduleRepository(),
        ),
        ChangeNotifierProvider(
          create: (context) => ScheduleProvider(
            scheduleRepository: context.read<FirebaseScheduleRepository>(),
          ),
        ),
        Provider<FirebaseLocationRepository>(
          create: (_) => FirebaseLocationRepository(),
        ),
        ChangeNotifierProvider(
          create: (context) => MapProvider(
            locationRepository: context.read<FirebaseLocationRepository>(),
          ),
        ),
        Provider<WordPressService>(
          create: (_) => WordPressService(
            baseUrl: 'https://public-api.wordpress.com/wp/v2/sites/notices5.wordpress.com',
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => WordPressNoticeProvider(
            wordPressService: context.read<WordPressService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Campus Companion',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    // Check auth state when the app starts
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuthState();

    setState(() {
      _isInitializing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final scheduleProvider = context.read<ScheduleProvider>();

    // Show loading while checking initial auth state
    if (_isInitializing) {
      return _buildLoadingScreen();
    }

    // Show main screen if authenticated, login screen if not
    if (authProvider.isAuthenticated) {
      print('=== AUTH WRAPPER: User is authenticated, showing MainScreen ===');

      // Fetch schedule data for the current user
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scheduleProvider.fetchUserSchedule(authProvider.currentUser);
      });

      return const MainScreen();
    } else {
      print('=== AUTH WRAPPER: User is not authenticated, showing LoginScreen ===');

      // Clear schedule data when user logs out
      WidgetsBinding.instance.addPostFrameCallback((_) {
        scheduleProvider.clearScheduleData();
      });

      return LoginScreen(
        onLoginSuccess: () {
          print('=== AUTH WRAPPER: Login success callback triggered ===');
        },
        onNavigateToSignUp: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sign up feature coming soon!')),
          );
        },
      );
    }
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: AppColors.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 20),
            Text(
              'Campus Companion',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Loading...',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}