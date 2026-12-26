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
import 'incident_status.dart' as _ikduxsi0;

/// An open report in the same zone, as shown to someone about to report. It
/// says nothing about who reported it.
abstract class NearbyProblem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  NearbyProblem._({
    required this.incidentId,
    required this.title,
    this.categoryKey,
    required this.status,
    required this.people,
    required this.joined,
  });

  factory NearbyProblem({
    required int incidentId,
    required String title,
    String? categoryKey,
    required _ikduxsi0.IncidentStatus status,
    required int people,
    required bool joined,
  }) = _NearbyProblemImpl;

  factory NearbyProblem.fromJson(Map<String, dynamic> jsonSerialization) {
    return NearbyProblem(
      incidentId: jsonSerialization['incidentId'] as int,
      title: jsonSerialization['title'] as String,
      categoryKey: jsonSerialization['categoryKey'] as String?,
      status: _ikduxsi0.IncidentStatus.fromJson(
        (jsonSerialization['status'] as String),
      ),
      people: jsonSerialization['people'] as int,
      joined: _isc.BoolJsonExtension.fromJson(jsonSerialization['joined']),
    );
  }

  int incidentId;

  String title;

  String? categoryKey;

  _ikduxsi0.IncidentStatus status;

  /// Everyone who has this problem, the first reporter included.
  int people;

  /// The caller already said "Me too".
  bool joined;

  /// Returns a shallow copy of this [NearbyProblem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  NearbyProblem copyWith({
    int? incidentId,
    String? title,
    String? categoryKey,
    _ikduxsi0.IncidentStatus? status,
    int? people,
    bool? joined,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'NearbyProblem',
      'incidentId': incidentId,
      'title': title,
      if (categoryKey != null) 'categoryKey': categoryKey,
      'status': status.toJson(),
      'people': people,
      'joined': joined,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'NearbyProblem',
      'incidentId': incidentId,
      'title': title,
      if (categoryKey != null) 'categoryKey': categoryKey,
      'status': status.toJson(),
      'people': people,
      'joined': joined,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _NearbyProblemImpl extends NearbyProblem {
  _NearbyProblemImpl({
    required int incidentId,
    required String title,
    String? categoryKey,
    required _ikduxsi0.IncidentStatus status,
    required int people,
    required bool joined,
  }) : super._(
         incidentId: incidentId,
         title: title,
         categoryKey: categoryKey,
         status: status,
         people: people,
         joined: joined,
       );

  /// Returns a shallow copy of this [NearbyProblem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  NearbyProblem copyWith({
    int? incidentId,
    String? title,
    Object? categoryKey = _Undefined,
    _ikduxsi0.IncidentStatus? status,
    int? people,
    bool? joined,
  }) {
    return NearbyProblem(
      incidentId: incidentId ?? this.incidentId,
      title: title ?? this.title,
      categoryKey: categoryKey is String? ? categoryKey : this.categoryKey,
      status: status ?? this.status,
      people: people ?? this.people,
      joined: joined ?? this.joined,
    );
  }
}
