import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/database_helper.dart';

class AuthProvider with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await DatabaseHelper.instance.getUserByEmail(email);
      
      if (user != null && user.isActive) {
        _currentUser = user;
        await _saveUserToPrefs(user);
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Invalid credentials or user is inactive';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(User user) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Check if user already exists
      final existingUser = await DatabaseHelper.instance.getUserByEmail(user.email);
      if (existingUser != null) {
        _error = 'User with this email already exists';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      await DatabaseHelper.instance.insertUser(user);
      _currentUser = user;
      await _saveUserToPrefs(user);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Registration failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _clearUserFromPrefs();
    notifyListeners();
  }

  Future<void> loadUserFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('current_user');
      if (userJson != null) {
        // Parse user from JSON stored in preferences
        // This is a simplified version - in production, you'd want proper JSON parsing
        _currentUser = await DatabaseHelper.instance.getUserByEmail(
          prefs.getString('user_email') ?? '',
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error loading user from preferences: $e');
    }
  }

  Future<void> _saveUserToPrefs(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', user.email);
    await prefs.setString('user_id', user.id);
  }

  Future<void> _clearUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_id');
  }

  bool hasPermission(String permission) {
    if (_currentUser == null) return false;
    
    final role = UserRole.values.firstWhere(
      (r) => r.name == _currentUser!.role,
      orElse: () => UserRole.staff,
    );
    
    return role.permissions.contains(permission);
  }

  bool canCreatePO() {
    return hasPermission('create');
  }

  bool canEditPO() {
    return hasPermission('edit');
  }

  bool canDeletePO() {
    return hasPermission('delete');
  }

  bool canViewPO() {
    return hasPermission('view');
  }

  bool canApprovePO() {
    return hasPermission('approve');
  }

  bool canRejectPO() {
    return hasPermission('reject');
  }

  bool canManageUsers() {
    return hasPermission('manage_users');
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
