import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:campus_companion_flutter/presentation/providers/auth_provider.dart';
import 'package:campus_companion_flutter/core/themes/colors.dart';

class SettingsItem {
  final String title;
  final IconData icon;
  final bool hasSwitch;
  final bool switchState;
  final Function(bool)? onSwitchChange;
  final VoidCallback? onTap;

  SettingsItem({
    required this.title,
    required this.icon,
    this.hasSwitch = false,
    this.switchState = false,
    this.onSwitchChange,
    this.onTap,
  });
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _darkModeEnabled = false;
  bool _pushNotificationsEnabled = true;
  bool _soundEffectsEnabled = true;
  bool _isSigningOut = false;

  Future<bool?> _showSignOutConfirmation(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sign Out',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('About Campus Companion'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Campus Companion is your all-in-one solution for campus life management.',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 12),
            Text(
              'Features:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('• Class Schedule Management'),
            Text('• Campus Navigation'),
            Text('• Notices and Announcements'),
            Text('• Event Tracking'),
            SizedBox(height: 12),
            Text(
              'Stay organized and never miss important campus updates!',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.currentUser;

    final settingsItems = [
      SettingsItem(
        title: 'Dark Mode',
        icon: Icons.dark_mode,
        hasSwitch: true,
        switchState: _darkModeEnabled,
        onSwitchChange: (value) {
          setState(() {
            _darkModeEnabled = value;
          });
        },
      ),
      SettingsItem(
        title: 'Push Notification',
        icon: Icons.notifications,
        hasSwitch: true,
        switchState: _pushNotificationsEnabled,
        onSwitchChange: (value) {
          setState(() {
            _pushNotificationsEnabled = value;
          });
        },
      ),
      SettingsItem(
        title: 'Sound Effects',
        icon: Icons.volume_up,
        hasSwitch: true,
        switchState: _soundEffectsEnabled,
        onSwitchChange: (value) {
          setState(() {
            _soundEffectsEnabled = value;
          });
        },
      ),
    ];

    final supportItems = [
      SettingsItem(
        title: 'Help & Support',
        icon: Icons.help,
        onTap: () {
          // TODO: Implement help & support navigation
        },
      ),
      SettingsItem(
        title: 'Privacy Policy',
        icon: Icons.privacy_tip,
        onTap: () {
          // TODO: Implement privacy policy navigation
        },
      ),
      SettingsItem(
        title: 'Terms of Service',
        icon: Icons.description,
        onTap: () {
          // TODO: Implement terms of service navigation
        },
      ),
    ];

    final aboutItems = [
      SettingsItem(
        title: 'About App',
        icon: Icons.info,
        onTap: () {
          _showAboutDialog(context);
        },
      ),
      SettingsItem(
        title: 'Version',
        icon: Icons.phone_android,
        onTap: () {
          // Show version info
        },
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            title: const Text(
              'Settings',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppColors.primaryColor,
            pinned: true,
            floating: true,
            actions: [
              IconButton(
                onPressed: () {
                  // TODO: Implement notifications
                },
                icon: const Icon(Icons.notifications_outlined),
                tooltip: 'Notifications',
              ),
            ],
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              const SizedBox(height: 16),

              // Account Section
              _buildSection(
                title: 'Account',
                children: [
                  ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person,
                        size: 24,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    title: Text(
                      user?.name ?? 'User Name',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      user?.email ?? 'user@email.com',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    trailing: Icon(
                      Icons.verified,
                      color: AppColors.primaryColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildInfoRow('Student ID', user?.studentId ?? 'N/A'),
                  _buildInfoRow('Department', user?.department ?? 'N/A'),
                  _buildInfoRow('Year', user?.year ?? 'N/A'),
                  _buildInfoRow('Semester', user?.semester ?? 'N/A'),
                ],
              ),

              // Preferences Section
              _buildSection(
                title: 'Preferences',
                children: settingsItems.asMap().entries.map((entry) =>
                    _buildSettingsItem(entry.value, entry.key == settingsItems.length - 1)
                ).toList(),
              ),

              // Support Section
              _buildSection(
                title: 'Support & Legal',
                children: supportItems.asMap().entries.map((entry) =>
                    _buildSettingsItem(entry.value, entry.key == supportItems.length - 1)
                ).toList(),
              ),

              // About Section
              _buildSection(
                title: 'About',
                children: aboutItems.asMap().entries.map((entry) =>
                    _buildSettingsItem(entry.value, entry.key == aboutItems.length - 1)
                ).toList(),
              ),

              // Sign Out Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Divider(),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isSigningOut ? null : () async {
                        final shouldSignOut = await _showSignOutConfirmation(context);
                        if (shouldSignOut ?? false) {
                          setState(() {
                            _isSigningOut = true;
                          });

                          try {
                            await authProvider.signOut();
                            // Navigate to login screen using MaterialApp routes
                            Navigator.of(context).pushNamedAndRemoveUntil(
                                '/login',
                                    (route) => false
                            );
                          } catch (e) {
                            _showErrorSnackBar(context, 'Sign out failed: ${e.toString()}');
                          } finally {
                            if (mounted) {
                              setState(() {
                                _isSigningOut = false;
                              });
                            }
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade600,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: _isSigningOut
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                          : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, size: 20),
                          SizedBox(width: 12),
                          Text(
                            'Sign Out',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),
              _buildAppVersion(),
              const SizedBox(height: 100),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsItem(SettingsItem item, bool isLastItem) {
    return Column(
      children: [
        ListTile(
          leading: Icon(
            item.icon,
            color: AppColors.primaryColor,
            size: 22,
          ),
          title: Text(
            item.title,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: item.hasSwitch
              ? Switch(
            value: item.switchState,
            onChanged: item.onSwitchChange,
            activeColor: AppColors.primaryColor,
          )
              : const Icon(
            Icons.chevron_right,
            color: Colors.grey,
          ),
          onTap: item.onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        ),
        if (!isLastItem) const Divider(height: 1),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppVersion() {
    return const Column(
      children: [
        Text(
          'Campus Companion',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Version 1.0.0',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
        SizedBox(height: 4),
        Text(
          '© 2024 Campus Companion. All rights reserved.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}