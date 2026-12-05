/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import '../hrms/user_account.dart' as _i2;
import '../hrms/employee.dart' as _i3;
import 'package:hrms_server/src/generated/protocol.dart' as _i4;

abstract class AuthResponse
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  AuthResponse._({
    required this.success,
    this.token,
    this.message,
    this.user,
    this.employee,
  });

  factory AuthResponse({
    required bool success,
    String? token,
    String? message,
    _i2.UserAccount? user,
    _i3.EmployeeRecord? employee,
  }) = _AuthResponseImpl;

  factory AuthResponse.fromJson(Map<String, dynamic> jsonSerialization) {
    return AuthResponse(
      success: _i1.BoolJsonExtension.fromJson(jsonSerialization['success']),
      token: jsonSerialization['token'] as String?,
      message: jsonSerialization['message'] as String?,
      user: jsonSerialization['user'] == null
          ? null
          : _i4.Protocol().deserialize<_i2.UserAccount>(
              jsonSerialization['user'],
            ),
      employee: jsonSerialization['employee'] == null
          ? null
          : _i4.Protocol().deserialize<_i3.EmployeeRecord>(
              jsonSerialization['employee'],
            ),
    );
  }

  bool success;

  String? token;

  String? message;

  _i2.UserAccount? user;

  _i3.EmployeeRecord? employee;

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  AuthResponse copyWith({
    bool? success,
    String? token,
    String? message,
    _i2.UserAccount? user,
    _i3.EmployeeRecord? employee,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AuthResponse',
      'success': success,
      if (token != null) 'token': token,
      if (message != null) 'message': message,
      if (user != null) 'user': user?.toJson(),
      if (employee != null) 'employee': employee?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AuthResponse',
      'success': success,
      if (token != null) 'token': token,
      if (message != null) 'message': message,
      if (user != null) 'user': user?.toJsonForProtocol(),
      if (employee != null) 'employee': employee?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AuthResponseImpl extends AuthResponse {
  _AuthResponseImpl({
    required bool success,
    String? token,
    String? message,
    _i2.UserAccount? user,
    _i3.EmployeeRecord? employee,
  }) : super._(
         success: success,
         token: token,
         message: message,
         user: user,
         employee: employee,
       );

  /// Returns a shallow copy of this [AuthResponse]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  AuthResponse copyWith({
    bool? success,
    Object? token = _Undefined,
    Object? message = _Undefined,
    Object? user = _Undefined,
    Object? employee = _Undefined,
  }) {
    return AuthResponse(
      success: success ?? this.success,
      token: token is String? ? token : this.token,
      message: message is String? ? message : this.message,
      user: user is _i2.UserAccount? ? user : this.user?.copyWith(),
      employee: employee is _i3.EmployeeRecord?
          ? employee
          : this.employee?.copyWith(),
    );
  }
}
