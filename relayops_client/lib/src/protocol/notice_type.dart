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

/// What a notice tells its reader. The app has a sentence for each.
enum NoticeType implements _isc.SerializableModel {
  /// To the assignee.
  taskAssigned,
  taskTaken,
  taskTimedOut,
  taskCancelled,
  workVerified,
  workRejected,

  /// To the reporter, and to those whose report was merged into it.
  reportAccepted,
  reportFixed,
  reportVerified,
  reportReopened,
  reportCancelled,

  /// To the admins.
  criticalReport,
  needsAssignment,
  toVerify,
  repeatProblem,

  /// To the admins and the assignee.
  overdue,

  /// To the reporter and the assignee, or the admins when there is none.
  comment;

  static NoticeType fromJson(String name) {
    switch (name) {
      case 'taskAssigned':
        return NoticeType.taskAssigned;
      case 'taskTaken':
        return NoticeType.taskTaken;
      case 'taskTimedOut':
        return NoticeType.taskTimedOut;
      case 'taskCancelled':
        return NoticeType.taskCancelled;
      case 'workVerified':
        return NoticeType.workVerified;
      case 'workRejected':
        return NoticeType.workRejected;
      case 'reportAccepted':
        return NoticeType.reportAccepted;
      case 'reportFixed':
        return NoticeType.reportFixed;
      case 'reportVerified':
        return NoticeType.reportVerified;
      case 'reportReopened':
        return NoticeType.reportReopened;
      case 'reportCancelled':
        return NoticeType.reportCancelled;
      case 'criticalReport':
        return NoticeType.criticalReport;
      case 'needsAssignment':
        return NoticeType.needsAssignment;
      case 'toVerify':
        return NoticeType.toVerify;
      case 'repeatProblem':
        return NoticeType.repeatProblem;
      case 'overdue':
        return NoticeType.overdue;
      case 'comment':
        return NoticeType.comment;
      default:
        throw ArgumentError(
          'Value "$name" cannot be converted to "NoticeType"',
        );
    }
  }

  @override
  String toJson() => name;

  @override
  String toString() => name;
}
