import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  bool _isAuthenticated = false;
  final ApiService _apiService = ApiService();

  // Getters
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _isAuthenticated;

  // Register
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.register(
        name: name,
        email: email,
        password: password,
      );

      if (response.status && response.data != null) {
        _isAuthenticated = true;
        _user = User(
          id: response.data!['user_id'] ?? 0,
          name: response.data!['name'] ?? '',
          email: response.data!['email'] ?? '',
        );
        await _saveUserData();
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Registration failed: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Login
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.login(
        email: email,
        password: password,
      );

      if (response.status && response.data != null) {
        _isAuthenticated = true;
        _user = User(
          id: response.data!['user_id'] ?? 0,
          name: response.data!['name'] ?? '',
          email: response.data!['email'] ?? '',
        );
        await _saveUserData();
        return true;
      } else {
        _error = response.message;
        return false;
      }
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Logout
  Future<void> logout() async {
    _isAuthenticated = false;
    _user = null;
    _error = null;
    await _clearUserData();
    notifyListeners();
  }

  // Save user data locally
  Future<void> _saveUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_user != null) {
        await prefs.setInt('user_id', _user!.id);
        await prefs.setString('user_name', _user!.name);
        await prefs.setString('user_email', _user!.email);
        await prefs.setBool('is_authenticated', true);
      }
    } catch (e) {
      // Handle save error silently
    }
  }

  // Clear user data locally
  Future<void> _clearUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_id');
      await prefs.remove('user_name');
      await prefs.remove('user_email');
      await prefs.setBool('is_authenticated', false);
    } catch (e) {
      // Handle clear error silently
    }
  }

  // Check if user is already logged in
  Future<void> checkAuthStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isAuthenticated = prefs.getBool('is_authenticated') ?? false;

      if (_isAuthenticated) {
        final userId = prefs.getInt('user_id');
        final userName = prefs.getString('user_name');
        final userEmail = prefs.getString('user_email');

        if (userId != null && userName != null && userEmail != null) {
          _user = User(id: userId, name: userName, email: userEmail);
        }
      }
    } catch (e) {
      _isAuthenticated = false;
      _user = null;
    }
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
