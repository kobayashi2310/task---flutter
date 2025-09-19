import 'package:flutter/material.dart';
import 'package:task_management_app/api/api_service.dart';
import 'package:task_management_app/service/secure_storage.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final SecureStorage _secureStorage = SecureStorage();

  bool _isAuthenticated = false;
  String? _token;

  bool get isAuthenticated => _isAuthenticated;

  AuthProvider() {
    _checkToken();
  }

  Future<void> _checkToken() async {
    _token = await _secureStorage.getToken();
    if (_token != null) {
      _isAuthenticated = true;
      notifyListeners();
    }
  }

  Future<bool> login(String username, String password) async {
    final token = await _apiService.login(username, password);
    if (token != null) {
      _token = token;
      _isAuthenticated = true;
      await _secureStorage.saveToken(token);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _isAuthenticated = false;
    await _secureStorage.deleteToken();
    notifyListeners();
  }
}
