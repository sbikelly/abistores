import 'package:shared_preferences/shared_preferences.dart';

import '../models/admin_user.dart';

class AdminAuthService {
  static const String _adminKey = 'admin_user';
  static const String _isLoggedInKey = 'admin_logged_in';

  // Default admin credentials (in production, these should be stored securely)
  static const String _defaultUsername = 'admin';
  static const String _defaultPassword = 'admin123';
  static const String _defaultEmail = 'admin@abistores.com';

  // Get current admin user
  Future<AdminUser?> getCurrentAdmin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final adminJson = prefs.getString(_adminKey);
      
      if (adminJson == null) return null;
      
      // Parse admin user from JSON
      final Map<String, dynamic> adminMap = Map<String, dynamic>.from(
        Uri.splitQueryString(adminJson)
      );
      
      // Convert string values back to proper types
      if (adminMap['id'] != null) {
        adminMap['id'] = int.tryParse(adminMap['id'].toString()) ?? 1;
      }
      if (adminMap['is_active'] != null) {
        adminMap['is_active'] = adminMap['is_active'] == '1' ? 1 : 0;
      }
      
      return AdminUser.fromMap(adminMap);
    } catch (e) {
      print('Error getting current admin: $e');
      return null;
    }
  }

  // Get admin permissions
  Future<List<String>> getPermissions() async {
    final admin = await getCurrentAdmin();
    if (admin == null) return [];

    switch (admin.role) {
      case 'super_admin':
        return [
          'manage_products',
          'manage_categories',
          'manage_users',
          'view_analytics',
          'manage_settings',
          'manage_orders',
        ];
      case 'admin':
        return [
          'manage_products',
          'manage_categories',
          'view_analytics',
          'manage_orders',
        ];
      case 'moderator':
        return [
          'manage_products',
          'view_analytics',
        ];
      default:
        return [];
    }
  }

  // Check if user has specific role
  Future<bool> hasRole(String role) async {
    final admin = await getCurrentAdmin();
    return admin?.role == role || admin?.role == 'super_admin';
  }

  // Check if admin is logged in
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Login admin user
  Future<AdminUser?> login(String username, String password) async {
    try {
      // For demo purposes, we'll use hardcoded credentials
      // In production, this would check against a database
      if (username == _defaultUsername && password == _defaultPassword) {
        final adminUser = AdminUser(
          id: 1,
          username: _defaultUsername,
          email: _defaultEmail,
          password: password,
          role: 'super_admin',
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
          lastLogin: DateTime.now(),
          isActive: true,
        );

        // Save login state
        await _saveLoginState(adminUser);
        return adminUser;
      }
      return null;
    } catch (e) {
      print('Admin login error: $e');
      return null;
    }
  }

  // Logout admin user
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_adminKey);
    await prefs.remove(_isLoggedInKey);
  }

  // Update last login time
  Future<void> updateLastLogin() async {
    try {
      final admin = await getCurrentAdmin();
      if (admin != null) {
        final updatedAdmin = admin.copyWith(lastLogin: DateTime.now());
        await _saveLoginState(updatedAdmin);
      }
    } catch (e) {
      print('Error updating last login: $e');
    }
  }

  // Save login state
  Future<void> _saveLoginState(AdminUser adminUser) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Convert admin user to query string format for storage
    final adminData = adminUser.toMap();
    final queryString = adminData.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&');
    
    await prefs.setString(_adminKey, queryString);
    await prefs.setBool(_isLoggedInKey, true);
  }
}
