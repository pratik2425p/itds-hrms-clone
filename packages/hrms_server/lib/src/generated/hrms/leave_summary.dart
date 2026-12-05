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

abstract class LeaveSummary
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  LeaveSummary._({
    required this.category,
    required this.totalQuotas,
    required this.consumed,
    required this.remaining,
  });

  factory LeaveSummary({
    required String category,
    required double totalQuotas,
    required double consumed,
    required double remaining,
  }) = _LeaveSummaryImpl;

  factory LeaveSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return LeaveSummary(
      category: jsonSerialization['category'] as String,
      totalQuotas: (jsonSerialization['totalQuotas'] as num).toDouble(),
      consumed: (jsonSerialization['consumed'] as num).toDouble(),
      remaining: (jsonSerialization['remaining'] as num).toDouble(),
    );
  }

  String category;

  double totalQuotas;

  double consumed;

  double remaining;

  /// Returns a shallow copy of this [LeaveSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  LeaveSummary copyWith({
    String? category,
    double? totalQuotas,
    double? consumed,
    double? remaining,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LeaveSummary',
      'category': category,
      'totalQuotas': totalQuotas,
      'consumed': consumed,
      'remaining': remaining,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LeaveSummary',
      'category': category,
      'totalQuotas': totalQuotas,
      'consumed': consumed,
      'remaining': remaining,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _LeaveSummaryImpl extends LeaveSummary {
  _LeaveSummaryImpl({
    required String category,
    required double totalQuotas,
    required double consumed,
    required double remaining,
  }) : super._(
         category: category,
         totalQuotas: totalQuotas,
         consumed: consumed,
         remaining: remaining,
       );

  /// Returns a shallow copy of this [LeaveSummary]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  LeaveSummary copyWith({
    String? category,
    double? totalQuotas,
    double? consumed,
    double? remaining,
  }) {
    return LeaveSummary(
      category: category ?? this.category,
      totalQuotas: totalQuotas ?? this.totalQuotas,
      consumed: consumed ?? this.consumed,
      remaining: remaining ?? this.remaining,
    );
  }
}
