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
import 'package:relayops_server/src/generated/protocol.dart' as _iw1xzc72;
import 'package:serverpod/serverpod.dart' as _is;
import 'member_info.dart' as _i2slp771;

/// A responder ranked for one incident.
abstract class Candidate
    implements _is.SerializableModel, _is.ProtocolSerialization {
  Candidate._({
    required this.member,
    required this.score,
    required this.skillMatch,
    required this.reason,
  });

  factory Candidate({
    required _i2slp771.MemberInfo member,
    required double score,
    required double skillMatch,
    required String reason,
  }) = _CandidateImpl;

  factory Candidate.fromJson(Map<String, dynamic> jsonSerialization) {
    return Candidate(
      member: _iw1xzc72.Protocol().deserialize<_i2slp771.MemberInfo>(
        jsonSerialization['member'],
      ),
      score: (jsonSerialization['score'] as num).toDouble(),
      skillMatch: (jsonSerialization['skillMatch'] as num).toDouble(),
      reason: jsonSerialization['reason'] as String,
    );
  }

  _i2slp771.MemberInfo member;

  double score;

  double skillMatch;

  String reason;

  /// Returns a shallow copy of this [Candidate]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Candidate copyWith({
    _i2slp771.MemberInfo? member,
    double? score,
    double? skillMatch,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Candidate',
      'member': member.toJson(),
      'score': score,
      'skillMatch': skillMatch,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Candidate',
      'member': member.toJsonForProtocol(),
      'score': score,
      'skillMatch': skillMatch,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _CandidateImpl extends Candidate {
  _CandidateImpl({
    required _i2slp771.MemberInfo member,
    required double score,
    required double skillMatch,
    required String reason,
  }) : super._(
         member: member,
         score: score,
         skillMatch: skillMatch,
         reason: reason,
       );

  /// Returns a shallow copy of this [Candidate]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Candidate copyWith({
    _i2slp771.MemberInfo? member,
    double? score,
    double? skillMatch,
    String? reason,
  }) {
    return Candidate(
      member: member ?? this.member.copyWith(),
      score: score ?? this.score,
      skillMatch: skillMatch ?? this.skillMatch,
      reason: reason ?? this.reason,
    );
  }
}
