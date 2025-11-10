import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:campus_companion_flutter/presentation/providers/auth_provider.dart';
import 'package:campus_companion_flutter/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/schedule/schedule_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/notice/notice_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/map/map_screen.dart';
import 'package:campus_companion_flutter/presentation/screens/settings/settings_screen.dart';

class BottomNavItem {
  final String title;
  final IconData icon;
  final String route;

  BottomNavItem({
    required this.title,
    required this.icon,
    required this.route,
  });
}

final List<BottomNavItem> bottomNavItems = [
  BottomNavItem(
    title: 'Home',
    icon: Icons.home,
    route: '/dashboard',
  ),
  BottomNavItem(
    title: 'Schedule',
    icon: Icons.schedule,
    route: '/schedule',
  ),
  BottomNavItem(
    title: 'Map',
    icon: Icons.map,
    route: '/map',
  ),
  BottomNavItem(
    title: 'Notice',
    icon: Icons.notifications,
    route: '/notices',
  ),
  BottomNavItem(
    title: 'Settings',
    icon: Icons.settings,
    route: '/settings',
  ),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ScheduleScreen(),
    const MapScreen(),
    const NoticeScreen(),
    const SettingsScreen(),
  ];

  final List<String> _appBarTitles = [
    'Campus Companion',
    'My Schedule',
    'Campus Map',
    'Campus Notices',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_appBarTitles[_currentIndex]),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 0,
        // Temporarily remove admin button until admin screens are created
        // actions: _currentIndex == 3 ? [ // Notices screen
        //   if (authProvider.currentUser?.isAdmin == true)
        //     IconButton(
        //       icon: const Icon(Icons.admin_panel_settings),
        //       onPressed: () => context.go('/admin/notices'),
        //     ),
        // ] : null,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: bottomNavItems.map((item) =>
            BottomNavigationBarItem(
              icon: Icon(item.icon),
              label: item.title,
            )
        ).toList(),
      ),
    );
  }
}