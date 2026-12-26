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
import 'package:relayops_client/src/protocol/protocol.dart' as _ihnpynzg;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'day_count.dart' as _iq2cjjdw;
import 'named_count.dart' as _inpqfg19;
import 'repeat_problem.dart' as _iuppvzps;

/// The last days of activity in a workspace, for the admin analytics screen.
abstract class AnalyticsSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AnalyticsSummary._({
    required this.days,
    required this.categories,
    required this.zones,
    required this.responders,
    required this.reported,
    required this.resolved,
    this.averageResolveSeconds,
    this.averageRating,
    required this.ratings,
    required this.repeats,
  });

  factory AnalyticsSummary({
    required List<_iq2cjjdw.DayCount> days,
    required List<_inpqfg19.NamedCount> categories,
    required List<_inpqfg19.NamedCount> zones,
    required List<_inpqfg19.NamedCount> responders,
    required int reported,
    required int resolved,
    int? averageResolveSeconds,
    double? averageRating,
    required int ratings,
    required List<_iuppvzps.RepeatProblem> repeats,
  }) = _AnalyticsSummaryImpl;

  factory AnalyticsSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return AnalyticsSummary(
      days: _ihnpynzg.Protocol().deserialize<List<_iq2cjjdw.DayCount>>(
        jsonSerialization['days'],
      ),
      categories: _ihnpynzg.Protocol().deserialize<List<_inpqfg19.NamedCount>>(
        jsonSerialization['categories'],
      ),
      zones: _ihnpynzg.Protocol().deserialize<List<_inpqfg19.NamedCount>>(
        jsonSerialization['zones'],
      ),
      responders: _ihnpynzg.Protocol().deserialize<List<_inpqfg19.NamedCount>>(
        jsonSerialization['responders'],
      ),
      reported: jsonSerialization['reported'] as int,
      resolved: jsonSerialization['resolved'] as int,
      averageResolveSeconds: jsonSerialization['averageResolveSeconds'] as int?,
      averageRating: (jsonSerialization['averageRating'] as num?)?.toDouble(),
      ratings: jsonSerialization['ratings'] as int,
      repeats: _ihnpynzg.Protocol().deserialize<List<_iuppvzps.RepeatProblem>>(
        jsonSerialization['repeats'],
      ),
    );
  }

  /// Oldest day first, one entry per day including quiet ones.
  List<_iq2cjjdw.DayCount> days;

  /// Category keys, most reported first.
  List<_inpqfg19.NamedCount> categories;

  /// Zone names, most reported first.
  List<_inpqfg19.NamedCount> zones;

  /// Responder names, most resolved first.
  List<_inpqfg19.NamedCount> responders;

  int reported;

  int resolved;

  /// Null until there is something to average.
  int? averageResolveSeconds;

  /// Average stars of the reports resolved in these days, and how many have any.
  double? averageRating;

  int ratings;

  /// Problems that keep coming back, over the last 30 days.
  List<_iuppvzps.RepeatProblem> repeats;

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AnalyticsSummary copyWith({
    List<_iq2cjjdw.DayCount>? days,
    List<_inpqfg19.NamedCount>? categories,
    List<_inpqfg19.NamedCount>? zones,
    List<_inpqfg19.NamedCount>? responders,
    int? reported,
    int? resolved,
    int? averageResolveSeconds,
    double? averageRating,
    int? ratings,
    List<_iuppvzps.RepeatProblem>? repeats,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AnalyticsSummary',
      'days': days.toJson(valueToJson: (v) => v.toJson()),
      'categories': categories.toJson(valueToJson: (v) => v.toJson()),
      'zones': zones.toJson(valueToJson: (v) => v.toJson()),
      'responders': responders.toJson(valueToJson: (v) => v.toJson()),
      'reported': reported,
      'resolved': resolved,
      if (averageResolveSeconds != null)
        'averageResolveSeconds': averageResolveSeconds,
      if (averageRating != null) 'averageRating': averageRating,
      'ratings': ratings,
      'repeats': repeats.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AnalyticsSummary',
      'days': days.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'categories': categories.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'zones': zones.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'responders': responders.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'reported': reported,
      'resolved': resolved,
      if (averageResolveSeconds != null)
        'averageResolveSeconds': averageResolveSeconds,
      if (averageRating != null) 'averageRating': averageRating,
      'ratings': ratings,
      'repeats': repeats.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _AnalyticsSummaryImpl extends AnalyticsSummary {
  _AnalyticsSummaryImpl({
    required List<_iq2cjjdw.DayCount> days,
    required List<_inpqfg19.NamedCount> categories,
    required List<_inpqfg19.NamedCount> zones,
    required List<_inpqfg19.NamedCount> responders,
    required int reported,
    required int resolved,
    int? averageResolveSeconds,
    double? averageRating,
    required int ratings,
    required List<_iuppvzps.RepeatProblem> repeats,
  }) : super._(
         days: days,
         categories: categories,
         zones: zones,
         responders: responders,
         reported: reported,
         resolved: resolved,
         averageResolveSeconds: averageResolveSeconds,
         averageRating: averageRating,
         ratings: ratings,
         repeats: repeats,
       );

  /// Returns a shallow copy of this [AnalyticsSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AnalyticsSummary copyWith({
    List<_iq2cjjdw.DayCount>? days,
    List<_inpqfg19.NamedCount>? categories,
    List<_inpqfg19.NamedCount>? zones,
    List<_inpqfg19.NamedCount>? responders,
    int? reported,
    int? resolved,
    Object? averageResolveSeconds = _Undefined,
    Object? averageRating = _Undefined,
    int? ratings,
    List<_iuppvzps.RepeatProblem>? repeats,
  }) {
    return AnalyticsSummary(
      days: days ?? this.days.map((e0) => e0.copyWith()).toList(),
      categories:
          categories ?? this.categories.map((e0) => e0.copyWith()).toList(),
      zones: zones ?? this.zones.map((e0) => e0.copyWith()).toList(),
      responders:
          responders ?? this.responders.map((e0) => e0.copyWith()).toList(),
      reported: reported ?? this.reported,
      resolved: resolved ?? this.resolved,
      averageResolveSeconds: averageResolveSeconds is int?
          ? averageResolveSeconds
          : this.averageResolveSeconds,
      averageRating: averageRating is double?
          ? averageRating
          : this.averageRating,
      ratings: ratings ?? this.ratings,
      repeats: repeats ?? this.repeats.map((e0) => e0.copyWith()).toList(),
    );
  }
}
