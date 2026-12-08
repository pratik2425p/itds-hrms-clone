import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'serverpod_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  UserAccount? _currentUser;
  EmployeeRecord? _currentEmployee;
  String? _sessionToken;
  bool _isInitialized = false;

  UserAccount? get currentUser => _currentUser;
  EmployeeRecord? get currentEmployee => _currentEmployee;
  String? get sessionToken => _sessionToken;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  String get displayName => _currentEmployee?.name ?? _currentUser?.name ?? 'Employee';
  String get employeeCode => _currentEmployee?.code ?? _currentUser?.employeeCode ?? '';
  String get role => _currentUser?.role ?? 'Employee';
  String get email => _currentUser?.email ?? '';
  String get initials => _currentEmployee?.initials ?? (_currentUser?.name != null && _currentUser!.name.isNotEmpty ? _currentUser!.name.substring(0, 1).toUpperCase() : 'U');

  bool get isAdmin => (_currentUser?.role ?? '').toLowerCase().contains('admin');
  bool get isManager =>
      isAdmin ||
      (_currentUser?.role ?? '').toLowerCase().contains('manager') ||
      (_currentUser?.role ?? '').toLowerCase().contains('lead') ||
      (_currentEmployee?.position ?? '').toLowerCase().contains('lead') ||
      (_currentEmployee?.position ?? '').toLowerCase().contains('manager') ||
      employeeCode == 'ITD001';

  /// Returns true if this user is authorized to review team approvals (Lead/Manager/Admin)
  bool get canReviewApprovals => isManager || isAdmin;

  static const String _keyToken = 'itd_auth_token';
  static const String _keyUser = 'itd_auth_user';
  static const String _keyEmployee = 'itd_auth_employee';

  /// Initializes and restores persistent session from localStorage on app load or refresh
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_keyToken);
      final userJson = prefs.getString(_keyUser);
      final employeeJson = prefs.getString(_keyEmployee);

      if (token != null && userJson != null) {
        _sessionToken = token;
        _currentUser = UserAccount.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        if (employeeJson != null) {
          _currentEmployee = EmployeeRecord.fromJson(jsonDecode(employeeJson) as Map<String, dynamic>);
        }
      }
    } catch (e) {
      debugPrint('Error restoring saved auth session: $e');
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<AuthResponse> login({
    required String emailOrCode,
    required String password,
  }) async {
    try {
      final res = await ServerpodService().login(
        emailOrCode: emailOrCode,
        password: password,
      );

      if (res.success && res.user != null) {
        _currentUser = res.user;
        _currentEmployee = res.employee;
        _sessionToken = res.token;

        // Persist session to local storage for automatic re-login on browser refresh
        try {
          final prefs = await SharedPreferences.getInstance();
          if (res.token != null) {
            await prefs.setString(_keyToken, res.token!);
          }
          await prefs.setString(_keyUser, jsonEncode(res.user!.toJson()));
          if (res.employee != null) {
            await prefs.setString(_keyEmployee, jsonEncode(res.employee!.toJson()));
          }
        } catch (e) {
          debugPrint('Error saving session to persistent storage: $e');
        }

        notifyListeners();
      }
      return res;
    } catch (e) {
      return AuthResponse(
        success: false,
        message: 'Connection error: $e',
      );
    }
  }

  Future<void> logout() async {
    if (_sessionToken != null) {
      try {
        await ServerpodService().logout(_sessionToken!);
      } catch (_) {}
    }
    _currentUser = null;
    _currentEmployee = null;
    _sessionToken = null;

    // Clear persistent session from storage
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyUser);
      await prefs.remove(_keyEmployee);
    } catch (e) {
      debugPrint('Error clearing persistent session: $e');
    }

    notifyListeners();
  }
}
