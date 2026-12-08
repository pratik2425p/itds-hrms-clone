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
import 'package:serverpod_client/serverpod_client.dart' as _i1;

abstract class UserAccount implements _i1.SerializableModel {
  UserAccount._({
    this.id,
    required this.email,
    required this.passwordHash,
    required this.employeeCode,
    required this.name,
    required this.role,
    required this.isActive,
    this.token,
  });

  factory UserAccount({
    int? id,
    required String email,
    required String passwordHash,
    required String employeeCode,
    required String name,
    required String role,
    required bool isActive,
    String? token,
  }) = _UserAccountImpl;

  factory UserAccount.fromJson(Map<String, dynamic> jsonSerialization) {
    return UserAccount(
      id: jsonSerialization['id'] as int?,
      email: jsonSerialization['email'] as String,
      passwordHash: jsonSerialization['passwordHash'] as String,
      employeeCode: jsonSerialization['employeeCode'] as String,
      name: jsonSerialization['name'] as String,
      role: jsonSerialization['role'] as String,
      isActive: _i1.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
      token: jsonSerialization['token'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String email;

  String passwordHash;

  String employeeCode;

  String name;

  String role;

  bool isActive;

  String? token;

  /// Returns a shallow copy of this [UserAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  UserAccount copyWith({
    int? id,
    String? email,
    String? passwordHash,
    String? employeeCode,
    String? name,
    String? role,
    bool? isActive,
    String? token,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'UserAccount',
      if (id != null) 'id': id,
      'email': email,
      'passwordHash': passwordHash,
      'employeeCode': employeeCode,
      'name': name,
      'role': role,
      'isActive': isActive,
      if (token != null) 'token': token,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UserAccountImpl extends UserAccount {
  _UserAccountImpl({
    int? id,
    required String email,
    required String passwordHash,
    required String employeeCode,
    required String name,
    required String role,
    required bool isActive,
    String? token,
  }) : super._(
         id: id,
         email: email,
         passwordHash: passwordHash,
         employeeCode: employeeCode,
         name: name,
         role: role,
         isActive: isActive,
         token: token,
       );

  /// Returns a shallow copy of this [UserAccount]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  UserAccount copyWith({
    Object? id = _Undefined,
    String? email,
    String? passwordHash,
    String? employeeCode,
    String? name,
    String? role,
    bool? isActive,
    Object? token = _Undefined,
  }) {
    return UserAccount(
      id: id is int? ? id : this.id,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      employeeCode: employeeCode ?? this.employeeCode,
      name: name ?? this.name,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      token: token is String? ? token : this.token,
    );
  }
}
