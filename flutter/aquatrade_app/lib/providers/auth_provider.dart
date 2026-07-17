import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/secure_storage_service.dart';
import '../data/models/user_model.dart';
import '../data/models/auth_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final SecureStorageService _storage = SecureStorageService();

  bool _isLoading = false;
  String _errorMessage = '';
  UserModel? _currentUser;
  bool _isAuthenticated = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;

  Future<void> restoreSession() async {
    final token = await _storage.getToken();
    if (token != null && token.isNotEmpty) {
      _isAuthenticated = true;
      final roleStr = await _storage.getRole();
      Role role = Role.BUYER;
      if (roleStr == 'SELLER') role = Role.SELLER;
      if (roleStr == 'ADMIN') role = Role.ADMIN;
      
      _currentUser = UserModel(
        id: await _storage.getUserId() ?? '',
        email: 'user@aquatrade.ai', // Will fetch real info later if needed
        fullName: 'Người dùng',
        role: role,
        createdAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final data = await _authService.login(email, password);
      _isAuthenticated = true;
      
      Role role = Role.BUYER;
      if (data['role'] == 'SELLER') role = Role.SELLER;
      if (data['role'] == 'ADMIN') role = Role.ADMIN;

      _currentUser = UserModel(
        id: data['userId'] ?? '',
        email: email,
        fullName: 'Người dùng (Demo)',
        role: role,
        createdAt: DateTime.now(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      await _authService.register(fullName, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      throw e;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _authService.logout();
    } catch (_) {}
    _isAuthenticated = false;
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }
}
