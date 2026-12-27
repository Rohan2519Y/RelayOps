import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/assignment_service.dart';
import '../services/event_bus.dart';
import '../services/server_cache.dart';
import '../services/incident_state_machine.dart';
import '../services/task_service.dart';
import '../services/workspace_guard.dart';
import '../util/validators.dart';

/// A person's own settings, and the team for admins.
class MemberEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// The caller as a member of this workspace.
  Future<MemberInfo> myProfile(Session session, int workspaceId) async => info(
    await WorkspaceGuard.requireMember(session, workspaceId, fresh: true),
  );

  /// Changes the name others see, in this workspace.
  Future<MemberInfo> setMyName(
    Session session,
    int workspaceId,
    String name,
  ) async {
    final member = await WorkspaceGuard.requireMember(session, workspaceId);
    final clean = requireText(
      name,
      field: 'Your name',
      minLength: 2,
      maxLength: 60,
    );
    return _save(session, member.id!, (m) => m.copyWith(displayName: clean));
  }

  /// Sets whether the caller can take work.
  ///
  /// Only available responders are given tasks automatically.
  Future<MemberInfo> setMyAvailability(
    Session session,
    int workspaceId,
    Availability availability,
  ) async {
    final member = await _requireWorker(session, workspaceId);
    return _save(
      session,
      member.id!,
      (m) => m.copyWith(availability: availability),
    );
  }

  /// Changes where the caller usually is. Tasks nearby are preferred. Null for
  /// none.
  Future<MemberInfo> setMyZone(
    Session session,
    int workspaceId,
    String? zone,
  ) async {
    final member = await _requireWorker(session, workspaceId);
    await _requireZone(session, workspaceId, zone);
    return _save(session, member.id!, (m) => m.copyWith(zone: zone));
  }

  /// The team, for admins.
  Future<List<MemberInfo>> listMembers(Session session, int workspaceId) async {
    await _requireAdmin(session, workspaceId);
    final members = await WorkspaceMember.db.find(
      session,
      where: (t) => t.workspaceId.equals(workspaceId),
      orderBy: (t) => t.displayName,
      limit: 200,
    );
    return members.map(info).toList();
  }

  /// Changes a member's role.
  ///
  /// A workspace keeps at least one admin. Someone who stops being a responder
  /// hands their open tasks back.
  Future<MemberInfo> updateMemberRole(
    Session session,
    int workspaceId,
    int memberId,
    MemberRole role,
  ) async {
    await _requireAdmin(session, workspaceId);
    final released = <int>[];
    final updated = await EventBus.transaction(session, (
      transaction,
      events,
    ) async {
      released.clear();
      // Locked so that two admins cannot demote each other at once.
      final admins = await WorkspaceMember.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) & t.role.equals(MemberRole.admin),
        orderBy: (t) => t.id,
        lockMode: LockMode.forUpdate,
        transaction: transaction,
      );
      // Locked too: the whole row is written back, and the member may be
      // changing their own availability or zone right now.
      final target = await _find(
        session,
        workspaceId,
        memberId,
        transaction: transaction,
        lockMode: LockMode.forUpdate,
      );
      if (role != MemberRole.admin &&
          admins.length == 1 &&
          admins.single.id == memberId) {
        throw RelayException(
          code: RelayErrorCode.invalidInput,
          message: 'A workspace needs at least one admin.',
        );
      }
      var changed = await WorkspaceMember.db.updateRow(
        session,
        target.copyWith(
          role: role,
          availability: role == MemberRole.reporter
              ? Availability.offline
              : target.availability,
        ),
        transaction: transaction,
      );
      await ServerCache.forgetMember(session, changed);
      if (role != MemberRole.responder) {
        final open = await Task.db.find(
          session,
          where: (t) =>
              t.workspaceId.equals(workspaceId) &
              t.assigneeMemberId.equals(memberId) &
              t.status.inSet(openTaskStatuses),
          transaction: transaction,
        );
        for (final task in open) {
          final incident = await lockIncident(
            session,
            workspaceId,
            task.incidentId,
            transaction,
          );
          await returnToQueue(
            session,
            incident,
            task,
            as: TaskStatus.reassigned,
            eventType: 'reassigned',
            message: '${target.displayName} is no longer a responder',
            publishAs: 'status_changed',
            transaction: transaction,
            events: events,
          );
          released.add(task.incidentId);
        }
        changed = (await refreshTaskCount(session, memberId, transaction))!;
      }
      events.add(_changed(changed));
      return changed;
    });
    for (final incidentId in released) {
      await AssignmentService.assign(session, incidentId);
    }
    return info(updated);
  }

  /// Replaces a member's skills, which decide the tasks they get.
  Future<MemberInfo> updateMemberSkills(
    Session session,
    int workspaceId,
    int memberId,
    List<String> skills,
  ) async {
    await _requireAdmin(session, workspaceId);
    await _find(session, workspaceId, memberId);
    final known = (await ServerCache.rules(session, workspaceId)).skills;
    final keys = {for (final skill in known) skill.key};
    final chosen = skills.toSet();
    if (!keys.containsAll(chosen)) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Choose skills from the list.',
      );
    }
    return _save(
      session,
      memberId,
      (m) => m.copyWith(skills: chosen.toList()),
    );
  }

  /// Changes where a member usually is. Null for none.
  Future<MemberInfo> updateMemberZone(
    Session session,
    int workspaceId,
    int memberId,
    String? zone,
  ) async {
    await _requireAdmin(session, workspaceId);
    await _find(session, workspaceId, memberId);
    await _requireZone(session, workspaceId, zone);
    return _save(session, memberId, (m) => m.copyWith(zone: zone));
  }

  static MemberInfo info(WorkspaceMember member) => MemberInfo(
    memberId: member.id!,
    displayName: member.displayName,
    role: member.role,
    availability: member.availability,
    skills: member.skills,
    zone: member.zone,
    activeTaskCount: member.activeTaskCount,
  );

  static WorkspaceEvent _changed(WorkspaceMember member) => WorkspaceEvent(
    eventType: 'member_availability_changed',
    workspaceId: member.workspaceId,
    memberId: member.id,
  );

  /// Applies [change] to the freshly locked row and tells the watchers.
  Future<MemberInfo> _save(
    Session session,
    int memberId,
    WorkspaceMember Function(WorkspaceMember) change,
  ) => EventBus.transaction(session, (transaction, events) async {
    final member = (await WorkspaceMember.db.findById(
      session,
      memberId,
      lockMode: LockMode.forUpdate,
      transaction: transaction,
    ))!;
    final updated = await WorkspaceMember.db.updateRow(
      session,
      change(member),
      transaction: transaction,
    );
    await ServerCache.forgetMember(session, updated);
    events.add(_changed(updated));
    return info(updated);
  });

  Future<WorkspaceMember> _find(
    Session session,
    int workspaceId,
    int memberId, {
    Transaction? transaction,
    LockMode? lockMode,
  }) async {
    final member = await WorkspaceMember.db.findFirstRow(
      session,
      where: (t) => t.id.equals(memberId) & t.workspaceId.equals(workspaceId),
      transaction: transaction,
      lockMode: lockMode,
    );
    if (member == null) throw WorkspaceGuard.notFound('Member');
    return member;
  }

  Future<void> _requireZone(
    Session session,
    int workspaceId,
    String? zone,
  ) async {
    if (zone == null) return;
    final rules = await ServerCache.rules(session, workspaceId);
    if (!rules.zones.any((z) => z.name == zone)) {
      throw RelayException(
        code: RelayErrorCode.invalidInput,
        message: 'Choose a zone from the list.',
      );
    }
  }

  Future<WorkspaceMember> _requireWorker(Session session, int workspaceId) =>
      WorkspaceGuard.requireRole(session, workspaceId, {
        MemberRole.admin,
        MemberRole.responder,
      });

  Future<WorkspaceMember> _requireAdmin(Session session, int workspaceId) =>
      WorkspaceGuard.requireRole(
        session,
        workspaceId,
        {MemberRole.admin},
        // Changing people's roles never trusts a cached role.
        fresh: true,
      );
}
