import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import 'google_sheets_service.dart';

class AuthService with ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;

  Future<void> login(String username, String password,
      GoogleSheetsService sheetsService) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await sheetsService.fetchUsers();
      final user = await sheetsService.authenticateUser(username, password);

      if (user != null && user.isActive) {
        _currentUser = user;
        await _saveUserToPrefs(user);
        _error = null;
      } else if (user != null && !user.isActive) {
        _error = 'Account is deactivated';
      } else {
        _error = 'User not found';
      }
    } catch (e) {
      _error = 'Invalid username or password';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    await _clearUserFromPrefs();
    notifyListeners();
  }

  Future<void> loadUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString('username');

    if (username != null) {
      // In real app, you would fetch user from database
      // For now, create a placeholder user
      _currentUser = User(
        id: prefs.getString('userId') ?? 'U001',
        username: username,
        name: prefs.getString('name') ?? 'User',
        email: prefs.getString('email') ?? '',
        role: prefs.getString('role') ?? 'Developer',
        team: prefs.getString('team') ?? '',
        isActive: true,
        lastLogin: DateTime.now(),
        createdAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<void> _saveUserToPrefs(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', user.username);
    await prefs.setString('userId', user.id);
    await prefs.setString('name', user.name);
    await prefs.setString('email', user.email);
    await prefs.setString('role', user.role);
    await prefs.setString('team', user.team);
  }

  Future<void> _clearUserFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('userId');
    await prefs.remove('name');
    await prefs.remove('email');
    await prefs.remove('role');
    await prefs.remove('team');
  }
}
