import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'workspace_guard.dart';

/// Who may see and change an incident (PROMPT.md section 4).
class IncidentAccess {
  /// The incident, if [member] may see it. Otherwise "not found", so that a
  /// caller cannot learn which ids exist.
  static Future<Incident> requireVisible(
    Session session,
    WorkspaceMember member,
    int incidentId, {
    Transaction? transaction,
  }) async {
    final incident = await Incident.db.findFirstRow(
      session,
      where: (t) =>
          t.id.equals(incidentId) & t.workspaceId.equals(member.workspaceId),
      transaction: transaction,
    );
    if (incident == null) throw WorkspaceGuard.notFound('Incident');
    if (member.role == MemberRole.admin ||
        incident.reporterMemberId == member.id) {
      return incident;
    }
    if (member.role == MemberRole.responder) {
      final task = await Task.db.findFirstRow(
        session,
        where: (t) =>
            t.workspaceId.equals(member.workspaceId) &
            t.incidentId.equals(incidentId) &
            t.assigneeMemberId.equals(member.id!) &
            t.status.inSet(taskStatusesWithAccess),
        transaction: transaction,
      );
      if (task != null) return incident;
    }
    throw WorkspaceGuard.notFound('Incident');
  }

  /// True for incidents [member] has or had a task on, for use in a list query.
  /// The database does the matching, so no list of ids is read first.
  static Expression assignedTo(WorkspaceMember member, IncidentTable t) {
    final statuses = taskStatusesWithAccess.map((s) => "'${s.name}'").join(',');
    return Expression(
      '${t.id} IN (SELECT "incidentId" FROM task '
      'WHERE "workspaceId" = ${member.workspaceId} '
      'AND "assigneeMemberId" = ${member.id!} '
      'AND status IN ($statuses))',
    );
  }

  /// Admins may cancel anything not yet resolved. Reporters may cancel their
  /// own report until it is accepted. Responders may not cancel.
  static bool canCancel(WorkspaceMember member, Incident incident) =>
      switch (member.role) {
        MemberRole.admin => _unresolved.contains(incident.status),
        MemberRole.reporter =>
          incident.reporterMemberId == member.id &&
              _unaccepted.contains(incident.status),
        MemberRole.responder => false,
      };

  /// Only the person who reported it adds photos, while work is open.
  static bool canAddPhoto(WorkspaceMember member, Incident incident) =>
      incident.reporterMemberId == member.id &&
      incident.photoUrls.length < maxPhotos &&
      _unresolved.contains(incident.status);

  static const maxPhotos = 3;

  /// A responder who declined, timed out or was replaced loses access.
  static const taskStatusesWithAccess = {
    TaskStatus.pending,
    TaskStatus.accepted,
    TaskStatus.inProgress,
    TaskStatus.completed,
  };

  static const _unaccepted = {
    IncidentStatus.reported,
    IncidentStatus.triaged,
    IncidentStatus.assigned,
  };

  static const _unresolved = {
    ..._unaccepted,
    IncidentStatus.accepted,
    IncidentStatus.inProgress,
  };
}
