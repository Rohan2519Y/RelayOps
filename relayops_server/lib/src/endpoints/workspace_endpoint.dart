import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';

import '../generated/protocol.dart';
import '../seed/templates.dart';
import '../services/workspace_guard.dart';
import 'admin_endpoint.dart';
import 'incident_endpoint.dart';
import 'member_endpoint.dart';
import 'notice_endpoint.dart';
import 'task_endpoint.dart';
import '../util/invite_code.dart';
import '../util/rate_limiter.dart';
import '../util/validators.dart';

/// Workspaces: creating one, joining one and opening it.
class WorkspaceEndpoint extends Endpoint {
  static const _createLimiter = AttemptLimiter(
    'workspace-create',
    limit: 5,
    window: Duration(hours: 1),
  );
  static const _joinLimiter = AttemptLimiter(
    'workspace-join',
    limit: 5,
    window: Duration(minutes: 10),
  );

  @override
  bool get requireLogin => true;

  /// Creates a workspace from a template. The caller becomes its admin.
  Future<WorkspaceSummary> createWorkspace(
    Session session,
    String name,
    String templateKey,
  ) async {
    final authUserId = WorkspaceGuard.requireUser(session);
    final cleanName = requireText(
      name,
      field: 'Workspace name',
      minLength: 2,
      maxLength: 60,
    );
    final template = workspaceTemplates[templateKey];
    if (template == null) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Unknown workspace template.',
      );
    }
    await _createLimiter.acquire(session, authUserId.toString());
    final displayName = await _displayName(session, authUserId);

    // A clash on the invite code aborts the whole transaction, so retry it all.
    for (var attempt = 1; ; attempt++) {
      try {
        return await session.db.transaction((transaction) async {
          final workspace = await Workspace.db.insertRow(
            session,
            Workspace(
              name: cleanName,
              inviteCode: generateInviteCode(),
              templateKey: templateKey,
              createdByUserId: authUserId,
            ),
            transaction: transaction,
          );
          final member = await WorkspaceMember.db.insertRow(
            session,
            WorkspaceMember(
              workspaceId: workspace.id!,
              authUserId: authUserId,
              displayName: displayName,
              role: MemberRole.admin,
              skills: [],
            ),
            transaction: transaction,
          );
          await seedWorkspace(
            session,
            workspaceId: workspace.id!,
            template: template,
            transaction: transaction,
          );
          return _summary(workspace, member);
        });
      } on DatabaseUniqueViolationException {
        if (attempt >= 3) rethrow;
      }
    }
  }

  /// Joins as a reporter. Joining again keeps the existing role.
  Future<WorkspaceSummary> joinWorkspace(
    Session session,
    String inviteCode,
  ) async {
    final authUserId = WorkspaceGuard.requireUser(session);
    final limiterKey = authUserId.toString();
    await _joinLimiter.acquire(session, limiterKey);

    final code = normalizeInviteCode(inviteCode);
    final workspace = code.length == inviteCodeLength
        ? await Workspace.db.findFirstRow(
            session,
            where: (t) => t.inviteCode.equals(code),
          )
        : null;
    if (workspace == null) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'That invite code is not valid.',
      );
    }
    await _joinLimiter.release(session, limiterKey);

    Future<WorkspaceMember?> findMember() => WorkspaceMember.db.findFirstRow(
      session,
      where: (t) =>
          t.workspaceId.equals(workspace.id!) & t.authUserId.equals(authUserId),
    );

    var member = await findMember();
    if (member == null) {
      try {
        member = await WorkspaceMember.db.insertRow(
          session,
          WorkspaceMember(
            workspaceId: workspace.id!,
            authUserId: authUserId,
            displayName: await _displayName(session, authUserId),
            role: MemberRole.reporter,
            skills: [],
          ),
        );
      } on DatabaseUniqueViolationException {
        // The same user joined twice at once. The first request won.
        member = await findMember();
        if (member == null) rethrow;
      }
    }
    return _summary(workspace, member);
  }

  /// The workspaces the caller belongs to.
  Future<List<WorkspaceSummary>> listMyWorkspaces(Session session) async {
    final authUserId = WorkspaceGuard.requireUser(session);
    final memberships = await WorkspaceMember.db.find(
      session,
      where: (t) => t.authUserId.equals(authUserId),
      orderBy: (t) => t.joinedAt,
    );
    if (memberships.isEmpty) return [];
    final workspaces = await Workspace.db.find(
      session,
      where: (t) => t.id.inSet({for (final m in memberships) m.workspaceId}),
    );
    final byId = {for (final w in workspaces) w.id!: w};
    return [for (final m in memberships) _summary(byId[m.workspaceId]!, m)];
  }

  /// One workspace, as the caller sees it.
  Future<WorkspaceSummary> getWorkspace(
    Session session,
    int workspaceId,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final workspace = await Workspace.db.findById(session, workspaceId);
    if (workspace == null) throw WorkspaceGuard.notFound('Workspace');
    return _summary(workspace, member);
  }

  /// How many incidents the first screen shows; the app asks for this page
  /// size too.
  static const firstPage = 20;

  /// The workspace and everything its first screen shows, in one round trip
  /// instead of two after another. Each part comes from the same endpoint
  /// method the app would call on its own, so the access rules are the same.
  Future<WorkspaceHome> openWorkspace(
    Session session,
    int workspaceId,
  ) async {
    // Taken before reading, so a change made meanwhile counts as later.
    final loadedAt = DateTime.now().toUtc();
    final summary = await getWorkspace(session, workspaceId);
    final unread = NoticeEndpoint().unreadCount(session, workspaceId);
    switch (summary.role) {
      case MemberRole.admin:
        final admin = AdminEndpoint();
        final (incidents, dashboard, metadata, count) = await (
          IncidentEndpoint().listIncidents(
            session,
            workspaceId,
            limit: firstPage,
          ),
          admin.dashboardSummary(session, workspaceId),
          admin.workspaceMetadata(session, workspaceId),
          unread,
        ).wait;
        return WorkspaceHome(
          summary: summary,
          loadedAt: loadedAt,
          unread: count,
          incidents: incidents,
          dashboard: dashboard,
          metadata: metadata,
        );
      case MemberRole.responder:
        final (tasks, profile, zones, count) = await (
          TaskEndpoint().myTasks(session, workspaceId),
          MemberEndpoint().myProfile(session, workspaceId),
          IncidentEndpoint().listZones(session, workspaceId),
          unread,
        ).wait;
        return WorkspaceHome(
          summary: summary,
          loadedAt: loadedAt,
          unread: count,
          tasks: tasks,
          profile: profile,
          zones: zones,
        );
      case MemberRole.reporter:
        final (incidents, count) = await (
          IncidentEndpoint().listIncidents(
            session,
            workspaceId,
            limit: firstPage,
          ),
          unread,
        ).wait;
        return WorkspaceHome(
          summary: summary,
          loadedAt: loadedAt,
          unread: count,
          incidents: incidents,
        );
    }
  }

  /// Replaces the invite code. The old code stops working.
  Future<WorkspaceSummary> regenerateInviteCode(
    Session session,
    int workspaceId,
  ) async {
    final member = await WorkspaceGuard.requireRole(session, workspaceId, {
      MemberRole.admin,
    });
    final workspace = await Workspace.db.findById(session, workspaceId);
    if (workspace == null) throw WorkspaceGuard.notFound('Workspace');
    final updated = await Workspace.db.updateRow(
      session,
      workspace.copyWith(inviteCode: generateInviteCode()),
    );
    return _summary(updated, member);
  }

  WorkspaceSummary _summary(Workspace workspace, WorkspaceMember member) =>
      WorkspaceSummary(
        workspaceId: workspace.id!,
        name: workspace.name,
        templateKey: workspace.templateKey,
        memberId: member.id!,
        role: member.role,
        inviteCode: member.role == MemberRole.admin
            ? workspace.inviteCode
            : null,
      );

  /// The profile name, or the part of the email address before the @.
  Future<String> _displayName(Session session, UuidValue authUserId) async {
    final profile = await const UserProfiles().maybeFindUserProfileByUserId(
      session,
      authUserId,
    );
    final name =
        profile?.fullName ??
        profile?.userName ??
        profile?.email?.split('@').first ??
        'Member';
    return name.length > 60 ? name.substring(0, 60) : name;
  }
}
