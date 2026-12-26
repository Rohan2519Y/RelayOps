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
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class DashboardSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DashboardSummary._({
    required this.open,
    required this.critical,
    required this.needsAssignment,
    required this.toVerify,
    required this.overdue,
    this.averageAssignSeconds,
    this.averageResolveSeconds,
    this.onTimePercent,
  });

  factory DashboardSummary({
    required int open,
    required int critical,
    required int needsAssignment,
    required int toVerify,
    required int overdue,
    int? averageAssignSeconds,
    int? averageResolveSeconds,
    int? onTimePercent,
  }) = _DashboardSummaryImpl;

  factory DashboardSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return DashboardSummary(
      open: jsonSerialization['open'] as int,
      critical: jsonSerialization['critical'] as int,
      needsAssignment: jsonSerialization['needsAssignment'] as int,
      toVerify: jsonSerialization['toVerify'] as int,
      overdue: jsonSerialization['overdue'] as int,
      averageAssignSeconds: jsonSerialization['averageAssignSeconds'] as int?,
      averageResolveSeconds: jsonSerialization['averageResolveSeconds'] as int?,
      onTimePercent: jsonSerialization['onTimePercent'] as int?,
    );
  }

  int open;

  int critical;

  int needsAssignment;

  int toVerify;

  /// Open and past the target time of their priority.
  int overdue;

  /// Null until there is something to average.
  int? averageAssignSeconds;

  int? averageResolveSeconds;

  /// Of the recent resolved reports, the share resolved in time.
  int? onTimePercent;

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DashboardSummary copyWith({
    int? open,
    int? critical,
    int? needsAssignment,
    int? toVerify,
    int? overdue,
    int? averageAssignSeconds,
    int? averageResolveSeconds,
    int? onTimePercent,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DashboardSummary',
      'open': open,
      'critical': critical,
      'needsAssignment': needsAssignment,
      'toVerify': toVerify,
      'overdue': overdue,
      if (averageAssignSeconds != null)
        'averageAssignSeconds': averageAssignSeconds,
      if (averageResolveSeconds != null)
        'averageResolveSeconds': averageResolveSeconds,
      if (onTimePercent != null) 'onTimePercent': onTimePercent,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DashboardSummary',
      'open': open,
      'critical': critical,
      'needsAssignment': needsAssignment,
      'toVerify': toVerify,
      'overdue': overdue,
      if (averageAssignSeconds != null)
        'averageAssignSeconds': averageAssignSeconds,
      if (averageResolveSeconds != null)
        'averageResolveSeconds': averageResolveSeconds,
      if (onTimePercent != null) 'onTimePercent': onTimePercent,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _DashboardSummaryImpl extends DashboardSummary {
  _DashboardSummaryImpl({
    required int open,
    required int critical,
    required int needsAssignment,
    required int toVerify,
    required int overdue,
    int? averageAssignSeconds,
    int? averageResolveSeconds,
    int? onTimePercent,
  }) : super._(
         open: open,
         critical: critical,
         needsAssignment: needsAssignment,
         toVerify: toVerify,
         overdue: overdue,
         averageAssignSeconds: averageAssignSeconds,
         averageResolveSeconds: averageResolveSeconds,
         onTimePercent: onTimePercent,
       );

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DashboardSummary copyWith({
    int? open,
    int? critical,
    int? needsAssignment,
    int? toVerify,
    int? overdue,
    Object? averageAssignSeconds = _Undefined,
    Object? averageResolveSeconds = _Undefined,
    Object? onTimePercent = _Undefined,
  }) {
    return DashboardSummary(
      open: open ?? this.open,
      critical: critical ?? this.critical,
      needsAssignment: needsAssignment ?? this.needsAssignment,
      toVerify: toVerify ?? this.toVerify,
      overdue: overdue ?? this.overdue,
      averageAssignSeconds: averageAssignSeconds is int?
          ? averageAssignSeconds
          : this.averageAssignSeconds,
      averageResolveSeconds: averageResolveSeconds is int?
          ? averageResolveSeconds
          : this.averageResolveSeconds,
      onTimePercent: onTimePercent is int? ? onTimePercent : this.onTimePercent,
    );
  }
}
