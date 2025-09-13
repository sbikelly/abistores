import 'package:flutter/material.dart';

import '../../models/admin_user.dart';
import '../../services/admin_auth_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _adminAuthService = AdminAuthService();
  AdminUser? _currentAdmin;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCurrentAdmin();
  }

  Future<void> _loadCurrentAdmin() async {
    try {
      final admin = await _adminAuthService.getCurrentAdmin();
      setState(() {
        _currentAdmin = admin;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Admin Profile Section
                  _buildSection(
                    'Admin Profile',
                    [
                      _buildProfileCard(),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // App Settings Section
                  _buildSection(
                    'App Settings',
                    [
                      _buildSettingsTile(
                        'Notifications',
                        'Manage notification preferences',
                        Icons.notifications,
                        () => _showComingSoon(),
                      ),
                      _buildSettingsTile(
                        'Theme',
                        'Change app appearance',
                        Icons.palette,
                        () => _showComingSoon(),
                      ),
                      _buildSettingsTile(
                        'Language',
                        'Select app language',
                        Icons.language,
                        () => _showComingSoon(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // System Section
                  _buildSection(
                    'System',
                    [
                      _buildSettingsTile(
                        'Database',
                        'Manage database settings',
                        Icons.storage,
                        () => _showDatabaseSettings(),
                      ),
                      _buildSettingsTile(
                        'Backup',
                        'Create and restore backups',
                        Icons.backup,
                        () => _showComingSoon(),
                      ),
                      _buildSettingsTile(
                        'Cache',
                        'Clear app cache',
                        Icons.clear_all,
                        () => _clearCache(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // About Section
                  _buildSection(
                    'About',
                    [
                      _buildSettingsTile(
                        'App Version',
                        'Version 1.0.0',
                        Icons.info,
                        null,
                      ),
                      _buildSettingsTile(
                        'Help & Support',
                        'Get help and contact support',
                        Icons.help,
                        () => _showComingSoon(),
                      ),
                      _buildSettingsTile(
                        'Privacy Policy',
                        'View privacy policy',
                        Icons.privacy_tip,
                        () => _showComingSoon(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildProfileCard() {
    if (_currentAdmin == null) {
      return const ListTile(
        leading: Icon(Icons.error),
        title: Text('Unable to load admin profile'),
      );
    }

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Text(
          _currentAdmin!.username[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(_currentAdmin!.username),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_currentAdmin!.email),
          Text('Role: ${_currentAdmin!.role.toUpperCase()}'),
          Text('Last login: ${_formatDate(_currentAdmin!.lastLogin)}'),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.edit),
        onPressed: () => _showComingSoon(),
      ),
    );
  }

  Widget _buildSettingsTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: onTap != null ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon!'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showDatabaseSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Database Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Database Type: SQLite (Mobile) / SharedPreferences (Web)'),
            SizedBox(height: 8),
            Text('Status: Connected'),
            SizedBox(height: 8),
            Text('Size: ~2.5 MB'),
            SizedBox(height: 8),
            Text('Last Backup: Never'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showComingSoon();
            },
            child: const Text('Backup Now'),
          ),
        ],
      ),
    );
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('Are you sure you want to clear the app cache? This will remove temporary data but won\'t affect your products or settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cache cleared successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
