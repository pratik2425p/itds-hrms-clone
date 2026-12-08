import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hrms_client/hrms_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'admin_serverpod_service.dart';

class AdminAuthService extends ChangeNotifier {
  static final AdminAuthService _instance = AdminAuthService._internal();
  factory AdminAuthService() => _instance;
  AdminAuthService._internal();

  UserAccount? _currentUser;
  EmployeeRecord? _currentEmployee;
  String? _sessionToken;
  bool _isInitialized = false;

  UserAccount? get currentUser => _currentUser;
  EmployeeRecord? get currentEmployee => _currentEmployee;
  String? get sessionToken => _sessionToken;
  bool get isLoggedIn => _currentUser != null;
  bool get isInitialized => _isInitialized;

  String get displayName => _currentUser?.name ?? _currentEmployee?.name ?? 'ITD HR Admin';
  String get employeeCode => _currentUser?.employeeCode ?? _currentEmployee?.code ?? 'HR001';
  String get role => _currentUser?.role ?? 'Admin & HR Operations Lead';
  String get email => _currentUser?.email ?? 'admin@itdhrms.com';
  String get initials => 'HA';

  static const String _keyAdminToken = 'itd_admin_auth_token';
  static const String _keyAdminUser = 'itd_admin_auth_user';
  static const String _keyAdminEmployee = 'itd_admin_auth_employee';

  /// Initializes and restores persistent session from localStorage on app load or refresh
  Future<void> init() async {
    if (_isInitialized) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_keyAdminToken);
      final userJson = prefs.getString(_keyAdminUser);
      final employeeJson = prefs.getString(_keyAdminEmployee);

      if (token != null && userJson != null) {
        _sessionToken = token;
        _currentUser = UserAccount.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
        if (employeeJson != null) {
          _currentEmployee = EmployeeRecord.fromJson(jsonDecode(employeeJson) as Map<String, dynamic>);
        }
      }
    } catch (e) {
      debugPrint('Error restoring saved admin auth session: $e');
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
      final res = await AdminServerpodService().login(
        emailOrCode: emailOrCode,
        password: password,
      );

      if (res.success && res.user != null) {
        final userRole = res.user!.role.toLowerCase();
        // Guard: Verify that the user has administrative privileges
        if (!userRole.contains('admin') && !userRole.contains('manager') && !userRole.contains('lead')) {
          return AuthResponse(
            success: false,
            message: 'Access Denied: You do not have administrative privileges to access this portal.',
          );
        }

        _currentUser = res.user;
        _currentEmployee = res.employee;
        _sessionToken = res.token;

        // Persist session to local storage for automatic re-login on browser refresh
        try {
          final prefs = await SharedPreferences.getInstance();
          if (res.token != null) {
            await prefs.setString(_keyAdminToken, res.token!);
          }
          await prefs.setString(_keyAdminUser, jsonEncode(res.user!.toJson()));
          if (res.employee != null) {
            await prefs.setString(_keyAdminEmployee, jsonEncode(res.employee!.toJson()));
          }
        } catch (e) {
          debugPrint('Error saving admin session: $e');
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
        await AdminServerpodService().logout(_sessionToken!);
      } catch (_) {}
    }
    _currentUser = null;
    _currentEmployee = null;
    _sessionToken = null;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyAdminToken);
      await prefs.remove(_keyAdminUser);
      await prefs.remove(_keyAdminEmployee);
    } catch (e) {
      debugPrint('Error clearing admin session: $e');
    }

    notifyListeners();
  }
}

