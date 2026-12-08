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

abstract class HolidayEntry implements _i1.SerializableModel {
  HolidayEntry._({
    this.id,
    required this.name,
    required this.date,
    required this.day,
    required this.type,
  });

  factory HolidayEntry({
    int? id,
    required String name,
    required String date,
    required String day,
    required String type,
  }) = _HolidayEntryImpl;

  factory HolidayEntry.fromJson(Map<String, dynamic> jsonSerialization) {
    return HolidayEntry(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      date: jsonSerialization['date'] as String,
      day: jsonSerialization['day'] as String,
      type: jsonSerialization['type'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String date;

  String day;

  String type;

  /// Returns a shallow copy of this [HolidayEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  HolidayEntry copyWith({
    int? id,
    String? name,
    String? date,
    String? day,
    String? type,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'HolidayEntry',
      if (id != null) 'id': id,
      'name': name,
      'date': date,
      'day': day,
      'type': type,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _HolidayEntryImpl extends HolidayEntry {
  _HolidayEntryImpl({
    int? id,
    required String name,
    required String date,
    required String day,
    required String type,
  }) : super._(
         id: id,
         name: name,
         date: date,
         day: day,
         type: type,
       );

  /// Returns a shallow copy of this [HolidayEntry]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  HolidayEntry copyWith({
    Object? id = _Undefined,
    String? name,
    String? date,
    String? day,
    String? type,
  }) {
    return HolidayEntry(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      day: day ?? this.day,
      type: type ?? this.type,
    );
  }
}
