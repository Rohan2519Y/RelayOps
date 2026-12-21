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

/// Incidents reported and resolved on one day (UTC).
abstract class DayCount
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DayCount._({
    required this.day,
    required this.reported,
    required this.resolved,
  });

  factory DayCount({
    required DateTime day,
    required int reported,
    required int resolved,
  }) = _DayCountImpl;

  factory DayCount.fromJson(Map<String, dynamic> jsonSerialization) {
    return DayCount(
      day: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['day']),
      reported: jsonSerialization['reported'] as int,
      resolved: jsonSerialization['resolved'] as int,
    );
  }

  DateTime day;

  int reported;

  int resolved;

  /// Returns a shallow copy of this [DayCount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DayCount copyWith({
    DateTime? day,
    int? reported,
    int? resolved,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DayCount',
      'day': day.toJson(),
      'reported': reported,
      'resolved': resolved,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DayCount',
      'day': day.toJson(),
      'reported': reported,
      'resolved': resolved,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DayCountImpl extends DayCount {
  _DayCountImpl({
    required DateTime day,
    required int reported,
    required int resolved,
  }) : super._(
         day: day,
         reported: reported,
         resolved: resolved,
       );

  /// Returns a shallow copy of this [DayCount]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DayCount copyWith({
    DateTime? day,
    int? reported,
    int? resolved,
  }) {
    return DayCount(
      day: day ?? this.day,
      reported: reported ?? this.reported,
      resolved: resolved ?? this.resolved,
    );
  }
}
