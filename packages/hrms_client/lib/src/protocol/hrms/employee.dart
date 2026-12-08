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

abstract class EmployeeRecord implements _i1.SerializableModel {
  EmployeeRecord._({
    this.id,
    required this.code,
    required this.name,
    required this.initials,
    required this.role,
    required this.department,
    required this.email,
    required this.position,
    this.mobile,
    this.joinedOn,
    this.branchLocation,
    this.gender,
    this.maritalStatus,
    this.bloodGroup,
  });

  factory EmployeeRecord({
    int? id,
    required String code,
    required String name,
    required String initials,
    required String role,
    required String department,
    required String email,
    required String position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  }) = _EmployeeRecordImpl;

  factory EmployeeRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return EmployeeRecord(
      id: jsonSerialization['id'] as int?,
      code: jsonSerialization['code'] as String,
      name: jsonSerialization['name'] as String,
      initials: jsonSerialization['initials'] as String,
      role: jsonSerialization['role'] as String,
      department: jsonSerialization['department'] as String,
      email: jsonSerialization['email'] as String,
      position: jsonSerialization['position'] as String,
      mobile: jsonSerialization['mobile'] as String?,
      joinedOn: jsonSerialization['joinedOn'] as String?,
      branchLocation: jsonSerialization['branchLocation'] as String?,
      gender: jsonSerialization['gender'] as String?,
      maritalStatus: jsonSerialization['maritalStatus'] as String?,
      bloodGroup: jsonSerialization['bloodGroup'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String code;

  String name;

  String initials;

  String role;

  String department;

  String email;

  String position;

  String? mobile;

  String? joinedOn;

  String? branchLocation;

  String? gender;

  String? maritalStatus;

  String? bloodGroup;

  /// Returns a shallow copy of this [EmployeeRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  EmployeeRecord copyWith({
    int? id,
    String? code,
    String? name,
    String? initials,
    String? role,
    String? department,
    String? email,
    String? position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'EmployeeRecord',
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'initials': initials,
      'role': role,
      'department': department,
      'email': email,
      'position': position,
      if (mobile != null) 'mobile': mobile,
      if (joinedOn != null) 'joinedOn': joinedOn,
      if (branchLocation != null) 'branchLocation': branchLocation,
      if (gender != null) 'gender': gender,
      if (maritalStatus != null) 'maritalStatus': maritalStatus,
      if (bloodGroup != null) 'bloodGroup': bloodGroup,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _EmployeeRecordImpl extends EmployeeRecord {
  _EmployeeRecordImpl({
    int? id,
    required String code,
    required String name,
    required String initials,
    required String role,
    required String department,
    required String email,
    required String position,
    String? mobile,
    String? joinedOn,
    String? branchLocation,
    String? gender,
    String? maritalStatus,
    String? bloodGroup,
  }) : super._(
         id: id,
         code: code,
         name: name,
         initials: initials,
         role: role,
         department: department,
         email: email,
         position: position,
         mobile: mobile,
         joinedOn: joinedOn,
         branchLocation: branchLocation,
         gender: gender,
         maritalStatus: maritalStatus,
         bloodGroup: bloodGroup,
       );

  /// Returns a shallow copy of this [EmployeeRecord]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  EmployeeRecord copyWith({
    Object? id = _Undefined,
    String? code,
    String? name,
    String? initials,
    String? role,
    String? department,
    String? email,
    String? position,
    Object? mobile = _Undefined,
    Object? joinedOn = _Undefined,
    Object? branchLocation = _Undefined,
    Object? gender = _Undefined,
    Object? maritalStatus = _Undefined,
    Object? bloodGroup = _Undefined,
  }) {
    return EmployeeRecord(
      id: id is int? ? id : this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      role: role ?? this.role,
      department: department ?? this.department,
      email: email ?? this.email,
      position: position ?? this.position,
      mobile: mobile is String? ? mobile : this.mobile,
      joinedOn: joinedOn is String? ? joinedOn : this.joinedOn,
      branchLocation: branchLocation is String?
          ? branchLocation
          : this.branchLocation,
      gender: gender is String? ? gender : this.gender,
      maritalStatus: maritalStatus is String?
          ? maritalStatus
          : this.maritalStatus,
      bloodGroup: bloodGroup is String? ? bloodGroup : this.bloodGroup,
    );
  }
}
