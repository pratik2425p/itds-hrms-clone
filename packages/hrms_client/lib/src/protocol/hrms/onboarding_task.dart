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

abstract class OnboardingTask implements _i1.SerializableModel {
  OnboardingTask._({
    this.id,
    required this.employeeCode,
    required this.employeeName,
    required this.flowType,
    required this.taskTitle,
    this.assignedTo,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
  });

  factory OnboardingTask({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String flowType,
    required String taskTitle,
    String? assignedTo,
    required bool isCompleted,
    DateTime? completedAt,
    required DateTime createdAt,
  }) = _OnboardingTaskImpl;

  factory OnboardingTask.fromJson(Map<String, dynamic> jsonSerialization) {
    return OnboardingTask(
      id: jsonSerialization['id'] as int?,
      employeeCode: jsonSerialization['employeeCode'] as String,
      employeeName: jsonSerialization['employeeName'] as String,
      flowType: jsonSerialization['flowType'] as String,
      taskTitle: jsonSerialization['taskTitle'] as String,
      assignedTo: jsonSerialization['assignedTo'] as String?,
      isCompleted: _i1.BoolJsonExtension.fromJson(
        jsonSerialization['isCompleted'],
      ),
      completedAt: jsonSerialization['completedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(
              jsonSerialization['completedAt'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String employeeCode;

  String employeeName;

  String flowType;

  String taskTitle;

  String? assignedTo;

  bool isCompleted;

  DateTime? completedAt;

  DateTime createdAt;

  /// Returns a shallow copy of this [OnboardingTask]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OnboardingTask copyWith({
    int? id,
    String? employeeCode,
    String? employeeName,
    String? flowType,
    String? taskTitle,
    String? assignedTo,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OnboardingTask',
      if (id != null) 'id': id,
      'employeeCode': employeeCode,
      'employeeName': employeeName,
      'flowType': flowType,
      'taskTitle': taskTitle,
      if (assignedTo != null) 'assignedTo': assignedTo,
      'isCompleted': isCompleted,
      if (completedAt != null) 'completedAt': completedAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _OnboardingTaskImpl extends OnboardingTask {
  _OnboardingTaskImpl({
    int? id,
    required String employeeCode,
    required String employeeName,
    required String flowType,
    required String taskTitle,
    String? assignedTo,
    required bool isCompleted,
    DateTime? completedAt,
    required DateTime createdAt,
  }) : super._(
         id: id,
         employeeCode: employeeCode,
         employeeName: employeeName,
         flowType: flowType,
         taskTitle: taskTitle,
         assignedTo: assignedTo,
         isCompleted: isCompleted,
         completedAt: completedAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [OnboardingTask]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OnboardingTask copyWith({
    Object? id = _Undefined,
    String? employeeCode,
    String? employeeName,
    String? flowType,
    String? taskTitle,
    Object? assignedTo = _Undefined,
    bool? isCompleted,
    Object? completedAt = _Undefined,
    DateTime? createdAt,
  }) {
    return OnboardingTask(
      id: id is int? ? id : this.id,
      employeeCode: employeeCode ?? this.employeeCode,
      employeeName: employeeName ?? this.employeeName,
      flowType: flowType ?? this.flowType,
      taskTitle: taskTitle ?? this.taskTitle,
      assignedTo: assignedTo is String? ? assignedTo : this.assignedTo,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt is DateTime? ? completedAt : this.completedAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
