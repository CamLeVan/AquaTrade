import 'package:flutter/material.dart';

import '../data/models/auth_model.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import '../shared_providers/role_provider.dart';

/// Auth + JWT.
/// - [login] / [register] → BE `/auth/*`, lưu token qua [AuthRepository]
/// - [loadProfile] → `GET /users/me` + [RoleProvider.syncAccountRoleOnly]
///   (không set canSell / SellerStatus)
class AuthProvider with ChangeNotifier {
  AuthProvider(this._repo);

  final AuthRepository _repo;

  bool _isLoading = false;
  UserModel? _currentUser;
  bool _isAuthenticated = false;
  String _errorMessage = '';

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  UserModel? get currentUser => _currentUser;

  Future<void> restoreSession() async {
    await loadProfile();
  }

  /// `GET /users/me`. Trả null nếu chưa login / BE down.
  Future<UserModel?> loadProfile({RoleProvider? roles}) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final user = await _repo.getCurrentUser();
      _currentUser = user;
      _isAuthenticated = true;
      roles?.syncAccountRoleOnly(_mapRole(user.role));
      return user;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  static UserRole _mapRole(Role role) {
    switch (role) {
      case Role.SELLER:
        return UserRole.seller;
      case Role.ADMIN:
        return UserRole.admin;
      case Role.BUYER:
        return UserRole.buyer;
    }
  }

  /// `POST /auth/login` + JWT. [rememberMe] map BE `LoginRequest.rememberMe`.
  Future<bool> login(
    String email,
    String password, {
    bool rememberMe = false,
    RoleProvider? roles,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final res = await _repo.login(
        email,
        password,
        rememberMe: rememberMe,
      );
      _isAuthenticated = res.token.isNotEmpty;
      if (_isAuthenticated) {
        await loadProfile(roles: roles);
      }
      return _isAuthenticated;
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// `POST /auth/register` + lưu JWT (AuthResponse).
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required Role role,
    String? companyName,
    RoleProvider? roles,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final res = await _repo.register(
        fullName: fullName,
        email: email,
        password: password,
        role: role,
        companyName: companyName,
      );
      _isAuthenticated = res.token.isNotEmpty;
      if (_isAuthenticated) {
        await loadProfile(roles: roles);
      }
      return _isAuthenticated;
    } catch (e) {
      _errorMessage = e.toString();
      _isAuthenticated = false;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await _repo.logout();
    } catch (_) {}
    _isAuthenticated = false;
    _currentUser = null;
    notifyListeners();
  }
}
