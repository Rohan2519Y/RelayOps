import 'dart:io';

import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';

import '../generated/protocol.dart';
import '../services/event_bus.dart';
import '../services/repeats.dart';
import '../services/server_cache.dart';
import '../services/targets.dart';
import '../util/invite_code.dart';
import 'templates.dart';

/// A ready-made workspace with people, reports in every state and a week of
/// history, so the app can be shown without any set-up. Three of the people
/// have logins that the sign-in screen offers as demo buttons.
///
/// Created when the server starts, if it does not exist yet. Many visitors share
/// it, so the server puts it back by itself when they have left
/// ([resetIfQuiet]).
/// Set `RELAYOPS_DEMO=off` to switch it off.
class DemoSeed {
  /// The shared password of the demo logins. They protect only demo data.
  static const password = 'Demo-RelayOps-2026!';
  static const adminEmail = 'demo-admin@example.com';
  static const responderEmail = 'demo-responder@example.com';
  static const reporterEmail = 'demo-reporter@example.com';
  static const workspaceName = 'Greenfield Campus';

  /// No change for this long means that the last visitor has left.
  static const quietFor = Duration(minutes: 30);

  /// Reset after this long even if nothing was reported, so that the reports
  /// look recent and changed settings, which leave no trace, are undone.
  static const refreshAfter = Duration(hours: 6);

  static bool get _off => Platform.environment['RELAYOPS_DEMO'] == 'off';

  static Future<void> run(Serverpod pod) async {
    if (_off) return;
    final session = await pod.createSession(enableLogging: false);
    try {
      if (await create(session)) {
        session.log('Demo workspace created');
      } else {
        // The host stops an idle server, so this is often the first chance.
        await resetIfQuiet(session);
      }
    } catch (error, stackTrace) {
      // A failed demo must never stop the server.
      session.log(
        'Demo workspace was not prepared',
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    } finally {
      await session.close();
    }
  }

  /// Returns false if the demo exists already.
  static Future<bool> create(Session session) async {
    final exists = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(adminEmail),
    );
    if (exists != null) return false;
    await session.db.transaction((tx) => _seed(session, tx));
    return true;
  }

  /// Resets the demo if a visitor changed it and has left, or if it is old.
  /// Returns whether it did.
  static Future<bool> resetIfQuiet(Session session, {DateTime? now}) async {
    if (_off) return false;
    final id = await _workspaceId(session);
    if (id == null) return false;
    final time = now ?? DateTime.now();
    if (!await _isDue(session, id, time)) return false;
    return reset(session, id, onlyIfDueAt: time);
  }

  static Future<bool> _isDue(
    Session session,
    int workspaceId,
    DateTime now, [
    Transaction? transaction,
  ]) async {
    final rows = await session.db.unsafeQuery(
      '''
      SELECT w."demoResetAt" AS reset, greatest(
        (SELECT max("updatedAt") FROM incident WHERE "workspaceId" = w.id),
        -- The server marks late reports by itself. That is not a visitor.
        (SELECT max("createdAt") FROM timeline_event
          WHERE "workspaceId" = w.id AND "eventType" <> 'overdue')
      ) AS changed
      FROM workspace w WHERE w.id = @id
      ''',
      parameters: QueryParameters.named({'id': workspaceId}),
      transaction: transaction,
    );
    final row = rows.first.toColumnMap();
    final reset = row['reset'] as DateTime?;
    final changed = row['changed'] as DateTime?;
    if (changed != null && now.difference(changed) < quietFor) return false;
    return reset == null ||
        now.difference(reset) >= refreshAfter ||
        (changed != null && changed.isAfter(reset));
  }

  /// Puts the demo workspace back as it was: the scripted reports are
  /// re-created from the current time, and the scripted people get their names,
  /// roles, skills, zones and availability back. People who joined later stay.
  ///
  /// With [onlyIfDueAt] it does nothing, and returns false, if someone else
  /// reset or changed the demo in the meantime.
  static Future<bool> reset(
    Session session,
    int workspaceId, {
    DateTime? onlyIfDueAt,
  }) async {
    final done = await session.db.transaction((tx) async {
      // One reset at a time.
      await Workspace.db.findById(
        session,
        workspaceId,
        lockMode: LockMode.forUpdate,
        transaction: tx,
      );
      if (onlyIfDueAt != null &&
          !await _isDue(session, workspaceId, onlyIfDueAt, tx)) {
        return false;
      }
      final members = await WorkspaceMember.db.find(
        session,
        where: (t) => t.workspaceId.equals(workspaceId),
        orderBy: (t) => t.id,
        transaction: tx,
      );
      // Visitors can rename the people they sign in as, or join under a name
      // that is taken, so go by login where there is one, then by who was first.
      final accounts = await EmailAccount.db.find(
        session,
        where: (t) =>
            t.email.inSet({adminEmail, responderEmail, reporterEmail}),
        transaction: tx,
      );
      final byUser = {for (final m in members) m.authUserId: m};
      final byEmail = {for (final a in accounts) a.email: byUser[a.authUserId]};
      final byName = {for (final m in members.reversed) m.displayName: m};
      WorkspaceMember scripted(String name, [String? email]) =>
          (email == null ? byName[name] : byEmail[email])?.copyWith(
            displayName: name,
          ) ??
          (throw RelayException(
            code: RelayErrorCode.conflict,
            message: 'The demo cannot be reset: $name was removed.',
          ));
      final priya = scripted('Priya Nair', adminEmail);
      final responders = [
        for (final spec in _responders) scripted(spec.name, spec.email),
      ];
      final reporters = [
        for (final (name, email) in _reporters) scripted(name, email),
      ];

      await Incident.db.deleteWhere(
        session,
        where: (t) => t.workspaceId.equals(workspaceId),
        transaction: tx,
      );
      Future<WorkspaceMember> restore(
        WorkspaceMember member,
        MemberRole role, {
        List<String> skills = const [],
        String? zone,
        Availability availability = Availability.offline,
      }) => WorkspaceMember.db.updateRow(
        session,
        member.copyWith(
          role: role,
          skills: skills,
          zone: zone,
          availability: availability,
          activeTaskCount: 0,
        ),
        transaction: tx,
      );
      final admin = await restore(priya, MemberRole.admin);
      final workers = <WorkspaceMember>[
        for (var i = 0; i < _responders.length; i++)
          await restore(
            responders[i],
            MemberRole.responder,
            skills: _responders[i].skills,
            zone: _responders[i].zone,
            availability: _responders[i].availability,
          ),
      ];
      final people = [
        for (final member in reporters)
          await restore(member, MemberRole.reporter),
      ];
      await _insertIncidents(
        session,
        tx,
        workspaceId,
        workspaceTemplates['facility']!,
        admin,
        workers,
        people,
      );
      return true;
    });
    if (!done) return false;
    // Members were rewritten in bulk.
    await ServerCache.clearAll(session);
    await EventBus.publish(
      session,
      WorkspaceEvent(eventType: 'demo_reset', workspaceId: workspaceId),
    );
    return true;
  }

  /// Whether [workspaceId] is the demo workspace, so that only it can be reset.
  static Future<bool> isDemo(Session session, int workspaceId) async =>
      await _workspaceId(session) == workspaceId;

  /// The first workspace of the demo admin. Visitors who sign in as the admin
  /// can create more, which are theirs and never reset.
  static Future<int?> _workspaceId(Session session) async {
    final account = await EmailAccount.db.findFirstRow(
      session,
      where: (t) => t.email.equals(adminEmail),
    );
    if (account == null) return null;
    final workspace = await Workspace.db.findFirstRow(
      session,
      where: (t) => t.createdByUserId.equals(account.authUserId),
      orderBy: (t) => t.id,
    );
    return workspace?.id;
  }

  static Future<WorkspaceMember> _person(
    Session session,
    Transaction tx,
    int workspaceId,
    String name,
    MemberRole role, {
    String? email,
    List<String> skills = const [],
    String? zone,
    Availability availability = Availability.offline,
  }) async {
    final user = await const AuthUsers().create(session, transaction: tx);
    await const UserProfiles().createUserProfile(
      session,
      user.id,
      UserProfileData(fullName: name, email: email),
      transaction: tx,
    );
    if (email != null) {
      await AuthServices.instance.emailIdp.admin.createEmailAuthentication(
        session,
        authUserId: user.id,
        email: email,
        password: password,
        transaction: tx,
      );
    }
    return WorkspaceMember.db.insertRow(
      session,
      WorkspaceMember(
        workspaceId: workspaceId,
        authUserId: user.id,
        displayName: name,
        role: role,
        availability: availability,
        skills: skills,
        zone: zone,
      ),
      transaction: tx,
    );
  }

  static Future<void> _seed(Session session, Transaction tx) async {
    final admin = await const AuthUsers().create(session, transaction: tx);
    final workspace = await Workspace.db.insertRow(
      session,
      Workspace(
        name: workspaceName,
        inviteCode: generateInviteCode(),
        templateKey: 'facility',
        createdByUserId: admin.id,
      ),
      transaction: tx,
    );
    final id = workspace.id!;
    final template = workspaceTemplates['facility']!;
    await seedWorkspace(
      session,
      workspaceId: id,
      template: template,
      transaction: tx,
    );

    // The admin was created above so that the workspace has an owner.
    await const UserProfiles().createUserProfile(
      session,
      admin.id,
      UserProfileData(fullName: 'Priya Nair', email: adminEmail),
      transaction: tx,
    );
    await AuthServices.instance.emailIdp.admin.createEmailAuthentication(
      session,
      authUserId: admin.id,
      email: adminEmail,
      password: password,
      transaction: tx,
    );
    final priya = await WorkspaceMember.db.insertRow(
      session,
      WorkspaceMember(
        workspaceId: id,
        authUserId: admin.id,
        displayName: 'Priya Nair',
        role: MemberRole.admin,
        skills: [],
      ),
      transaction: tx,
    );

    final responders = [
      for (final spec in _responders)
        await _person(
          session,
          tx,
          id,
          spec.name,
          MemberRole.responder,
          email: spec.email,
          skills: spec.skills,
          zone: spec.zone,
          availability: spec.availability,
        ),
    ];
    final reporters = [
      for (final (name, email) in _reporters)
        await _person(
          session,
          tx,
          id,
          name,
          MemberRole.reporter,
          email: email,
        ),
    ];
    await _insertIncidents(
      session,
      tx,
      id,
      template,
      priya,
      responders,
      reporters,
    );
  }

  static Future<void> _insertIncidents(
    Session session,
    Transaction tx,
    int id,
    WorkspaceTemplate template,
    WorkspaceMember priya,
    List<WorkspaceMember> responders,
    List<WorkspaceMember> reporters,
  ) async {
    final now = DateTime.now();
    final active = <int, int>{};
    final notices = <Notice>[];
    final timeline = <TimelineEvent>[];
    int? powerOutageId;
    for (final spec in _incidents) {
      final category = template.categories[spec.category]!;
      final reporter = reporters[spec.reporter];
      final worker = spec.responder == null
          ? null
          : responders[spec.responder!];
      final created = now.subtract(Duration(minutes: spec.ageMinutes));
      // Never in the future: that would look like a visitor's change.
      DateTime at(int minutes) {
        final time = created.add(Duration(minutes: minutes));
        return time.isAfter(now) ? now : time;
      }

      final done =
          spec.status == IncidentStatus.resolved ||
          spec.status == IncidentStatus.verified;
      final resolvedAt = done ? at(spec.workMinutes + 25) : null;
      final verifiedAt = spec.status == IncidentStatus.verified
          ? at(spec.workMinutes + 45)
          : null;
      final priority = spec.priority ?? category.$1;
      final dueAt = Targets.dueAt(created, priority);
      final late =
          openIncidentStatuses.contains(spec.status) &&
          !spec.duplicateOfPowerOutage &&
          dueAt.isBefore(now);
      final incident = await Incident.db.insertRow(
        session,
        Incident(
          workspaceId: id,
          reporterMemberId: reporter.id!,
          title: spec.text.length > 60
              ? '${spec.text.substring(0, 59)}…'
              : spec.text,
          description: spec.text,
          rawText: spec.text,
          categoryKey: spec.category,
          priority: priority,
          requiredSkills: category.$2,
          zoneName: spec.zone,
          status: spec.status,
          duplicateOfId: spec.duplicateOfPowerOutage ? powerOutageId : null,
          duplicateCount: spec.duplicateOfPowerOutage ? 0 : spec.duplicates,
          supportCount: spec.supporters.length,
          rating: spec.status == IncidentStatus.verified ? spec.rating : null,
          triageSource: TriageSource.rules,
          photoUrls: [],
          assignedMemberId:
              spec.status == IncidentStatus.cancelled ||
                  spec.status == IncidentStatus.triaged
              ? null
              : worker?.id,
          needsManualAssignment:
              spec.status == IncidentStatus.triaged &&
              !spec.duplicateOfPowerOutage,
          createdAt: created,
          updatedAt: resolvedAt ?? at(spec.workMinutes),
          resolvedAt: resolvedAt,
          verifiedAt: verifiedAt,
          dueAt: dueAt,
          overdueAt: late ? dueAt : null,
        ),
        transaction: tx,
      );
      if (spec.markPowerOutage) powerOutageId = incident.id;

      void event(
        int minutes,
        String type,
        String message, {
        WorkspaceMember? by,
        IncidentStatus? from,
        IncidentStatus? to,
      }) => timeline.add(
        TimelineEvent(
          workspaceId: id,
          incidentId: incident.id!,
          actorMemberId: by?.id,
          actorType: by == null ? ActorType.system : ActorType.user,
          fromStatus: from,
          toStatus: to,
          eventType: type,
          message: message,
          createdAt: at(minutes),
        ),
      );

      /// Only the people visitors can sign in as have a list to look at.
      void notice(
        WorkspaceMember? reader,
        NoticeType type,
        DateTime time, {
        WorkspaceMember? by,
        String? detail,
      }) {
        if (reader != priya &&
            reader != responders.first &&
            reader != reporters.first) {
          return;
        }
        notices.add(
          Notice(
            workspaceId: id,
            memberId: reader!.id!,
            incidentId: incident.id!,
            type: type,
            title: incident.title,
            actorName: by?.displayName,
            detail: detail,
            isRead: now.difference(time) > const Duration(hours: 12),
            createdAt: time,
          ),
        );
      }

      event(
        0,
        'created',
        'Reported in ${spec.zone}',
        by: reporter,
        to: IncidentStatus.reported,
      );
      event(
        0,
        'triaged',
        'Triage rules applied',
        from: IncidentStatus.reported,
        to: IncidentStatus.triaged,
      );
      for (final (index, who) in spec.supporters.indexed) {
        await IncidentSupport.db.insertRow(
          session,
          IncidentSupport(
            workspaceId: id,
            incidentId: incident.id!,
            memberId: reporters[who].id!,
          ),
          transaction: tx,
        );
        event(
          3 + index * 4,
          'supported',
          'Has this problem too',
          by: reporters[who],
        );
      }
      if (spec.repeats > 0) {
        notice(
          priya,
          NoticeType.repeatProblem,
          at(0),
          detail: Repeats.describe(spec.zone, spec.repeats),
        );
      }
      if (spec.duplicateOfPowerOutage) {
        event(
          1,
          'duplicate_merged',
          'Already reported and being handled (report #$powerOutageId)',
        );
        continue;
      }
      if (spec.status == IncidentStatus.cancelled) {
        event(
          20,
          'cancelled',
          'Cancelled',
          by: reporter,
          from: IncidentStatus.triaged,
          to: IncidentStatus.cancelled,
        );
        continue;
      }
      if (worker == null) {
        event(
          1,
          'escalated',
          'No responder available. Needs manual assignment.',
        );
        notice(priya, NoticeType.needsAssignment, at(1));
        continue;
      }

      final status = spec.status;
      final taskStatus = switch (status) {
        IncidentStatus.accepted => TaskStatus.accepted,
        IncidentStatus.inProgress => TaskStatus.inProgress,
        _ => TaskStatus.completed,
      };
      await Task.db.insertRow(
        session,
        Task(
          workspaceId: id,
          incidentId: incident.id!,
          assigneeMemberId: worker.id!,
          assignmentScore: spec.score.toDouble(),
          status: taskStatus,
          assignedAt: at(1),
          acceptedAt: at(4),
          startedAt: status == IncidentStatus.accepted ? null : at(9),
          completedAt: resolvedAt,
          acceptDeadline: at(4),
          proofPhotoUrls: [],
          resolutionNote: done ? spec.note : null,
        ),
        transaction: tx,
      );
      if (taskStatus != TaskStatus.completed) {
        active.update(worker.id!, (n) => n + 1, ifAbsent: () => 1);
      }
      event(
        1,
        'assigned',
        'Assigned to ${worker.displayName}: skill match 100%, '
            '${spec.score >= 90 ? 'same zone, ' : ''}'
            '0 active tasks',
        from: IncidentStatus.triaged,
        to: IncidentStatus.assigned,
      );
      event(
        4,
        'accepted',
        'Accepted',
        by: worker,
        from: IncidentStatus.assigned,
        to: IncidentStatus.accepted,
      );
      notice(worker, NoticeType.taskAssigned, at(1));
      notice(reporter, NoticeType.reportAccepted, at(4), by: worker);
      if (late) {
        final minutes = dueAt.difference(created).inMinutes;
        event(
          minutes,
          'overdue',
          'Past its target time. The admins were told.',
        );
        notice(priya, NoticeType.overdue, dueAt);
        notice(worker, NoticeType.overdue, dueAt);
      }
      if (status == IncidentStatus.accepted) continue;
      event(
        9,
        'started',
        'Work started',
        by: worker,
        from: IncidentStatus.accepted,
        to: IncidentStatus.inProgress,
      );
      if (status == IncidentStatus.inProgress) {
        if (spec.comment != null) {
          event(15, 'comment', spec.comment!, by: priya);
        }
        continue;
      }
      event(
        spec.workMinutes + 25,
        'resolved',
        'Resolved: ${spec.note}',
        by: worker,
        from: IncidentStatus.inProgress,
        to: IncidentStatus.resolved,
      );
      notice(
        priya,
        NoticeType.toVerify,
        resolvedAt!,
        by: worker,
        detail: spec.note,
      );
      notice(reporter, NoticeType.reportFixed, resolvedAt, by: worker);
      if (status == IncidentStatus.verified) {
        event(
          spec.workMinutes + 45,
          'verified',
          'Resolution verified',
          by: priya,
          from: IncidentStatus.resolved,
          to: IncidentStatus.verified,
        );
        event(
          spec.workMinutes + 60,
          'rated',
          'Rated ${spec.rating} out of 5',
          by: reporter,
        );
        notice(worker, NoticeType.workVerified, verifiedAt!, by: priya);
        notice(reporter, NoticeType.reportVerified, verifiedAt, by: priya);
      }
    }
    // Both lists are read by id, so the oldest goes in first. Steps at the same
    // time keep their order.
    final steps = timeline.indexed.toList()
      ..sort((a, b) {
        final byTime = a.$2.createdAt.compareTo(b.$2.createdAt);
        return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
      });
    await TimelineEvent.db.insert(session, [
      for (final (_, step) in steps) step,
    ], transaction: tx);
    notices.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    await Notice.db.insert(session, notices, transaction: tx);
    for (final worker in responders) {
      await WorkspaceMember.db.updateRow(
        session,
        worker.copyWith(activeTaskCount: active[worker.id] ?? 0),
        transaction: tx,
      );
    }
    await Workspace.db.updateById(
      session,
      id,
      columnValues: (t) => [t.demoResetAt(DateTime.now())],
      transaction: tx,
    );
  }
}

class _ResponderSpec {
  const _ResponderSpec(
    this.name,
    this.skills,
    this.zone,
    this.availability, {
    this.email,
  });

  final String name;
  final List<String> skills;
  final String zone;
  final Availability availability;
  final String? email;
}

const _responders = <_ResponderSpec>[
  _ResponderSpec(
    'Ravi Kumar',
    ['plumbing', 'electrical'],
    'Block A',
    Availability.available,
    email: DemoSeed.responderEmail,
  ),
  _ResponderSpec(
    'Sana Ali',
    ['electrical', 'hvac'],
    'Block B',
    Availability.available,
  ),
  _ResponderSpec(
    'Dev Patel',
    ['hvac', 'cleaning'],
    'Cafeteria',
    Availability.busy,
  ),
  _ResponderSpec(
    'Maya Singh',
    ['security', 'first_aid'],
    'Lobby',
    Availability.available,
  ),
  _ResponderSpec(
    'Omar Khan',
    ['general', 'cleaning'],
    'Parking',
    Availability.offline,
  ),
];

const _reporters = <(String, String?)>[
  ('Anita Rao', DemoSeed.reporterEmail),
  ('Karan Mehta', null),
  ('Neha Joshi', null),
  ('Arjun Das', null),
  ('Isha Verma', null),
  ('Vikram Rao', null),
  ('Zoya Khan', null),
];

/// One scripted report. Times are minutes before now.
class _Spec {
  const _Spec(
    this.text,
    this.zone,
    this.category,
    this.reporter,
    this.ageMinutes,
    this.status, {
    this.responder,
    this.priority,
    this.note = '',
    this.workMinutes = 20,
    this.score = 95,
    this.comment,
    this.duplicates = 0,
    this.supporters = const [],
    this.rating = 5,
    this.repeats = 0,
    this.markPowerOutage = false,
    this.duplicateOfPowerOutage = false,
  });

  final String text;
  final String zone;
  final String category;
  final int reporter;
  final int ageMinutes;
  final IncidentStatus status;
  final int? responder;
  final Priority? priority;
  final String note;
  final int workMinutes;
  final int score;
  final String? comment;
  final int duplicates;

  /// Reporters who said "Me too".
  final List<int> supporters;

  /// Stars, if it was verified.
  final int rating;

  /// How often this came back, if the admin was told so.
  final int repeats;
  final bool markPowerOutage;
  final bool duplicateOfPowerOutage;
}

const _h = 60;
const _d = 24 * 60;

const _incidents = <_Spec>[
  _Spec(
    'Hand basin leaking in the Block A washroom',
    'Block A',
    'plumbing',
    2,
    13 * _d,
    IncidentStatus.verified,
    responder: 0,
    note: 'Tightened the pipe under the basin',
    rating: 3,
  ),
  _Spec(
    'Water leaking from the ceiling near the lift',
    'Lobby',
    'plumbing',
    0,
    12 * _d,
    IncidentStatus.verified,
    responder: 0,
    note: 'Replaced the cracked joint and dried the area',
  ),
  _Spec(
    'Socket sparking in the print room',
    'Block A',
    'electrical',
    1,
    11 * _d + 4 * _h,
    IncidentStatus.verified,
    responder: 1,
    note: 'Replaced the socket and tested the circuit',
  ),
  _Spec(
    'Air conditioning not cooling in conference room B',
    'Block B',
    'hvac',
    2,
    10 * _d,
    IncidentStatus.verified,
    responder: 2,
    note: 'Cleaned the filter and recharged the unit',
  ),
  _Spec(
    'Spilled coffee and broken glass in the corridor',
    'Block A',
    'cleaning',
    3,
    9 * _d - 2 * _h,
    IncidentStatus.verified,
    responder: 4,
    note: 'Cleaned and swept the corridor',
    workMinutes: 10,
  ),
  _Spec(
    'Gate barrier stuck open at the main entrance',
    'Parking',
    'security',
    4,
    8 * _d + _h,
    IncidentStatus.verified,
    responder: 3,
    note: 'Reset the barrier controller',
  ),
  _Spec(
    'Streetlight out in the parking area',
    'Parking',
    'electrical',
    5,
    7 * _d,
    IncidentStatus.verified,
    responder: 1,
    note: 'Replaced the lamp',
    workMinutes: 35,
    rating: 4,
  ),
  _Spec(
    'Tap running non-stop in the cafeteria kitchen',
    'Cafeteria',
    'plumbing',
    6,
    6 * _d + 3 * _h,
    IncidentStatus.verified,
    responder: 0,
    note: 'Replaced the washer',
  ),
  _Spec(
    'Visitor fainted near reception',
    'Lobby',
    'medical',
    0,
    5 * _d,
    IncidentStatus.verified,
    responder: 3,
    note: 'Gave first aid and called the family',
    workMinutes: 8,
  ),
  _Spec(
    'Rooftop vent making a loud noise',
    'Rooftop',
    'hvac',
    1,
    4 * _d + 2 * _h,
    IncidentStatus.verified,
    responder: 2,
    note: 'Tightened the fan mount',
    rating: 4,
    score: 80,
  ),
  _Spec(
    'Light flickering in the stairwell',
    'Block B',
    'electrical',
    2,
    3 * _d,
    IncidentStatus.verified,
    responder: 1,
    note: 'Changed the ballast',
  ),
  _Spec(
    'Blocked drain flooding the washroom',
    'Block A',
    'plumbing',
    3,
    2 * _d,
    IncidentStatus.verified,
    responder: 0,
    note: 'Cleared the blockage',
    workMinutes: 30,
  ),
  _Spec(
    'Trash overflowing outside the cafeteria',
    'Cafeteria',
    'cleaning',
    4,
    _d + 6 * _h,
    IncidentStatus.verified,
    responder: 4,
    note: 'Emptied the bins and added a pickup',
    score: 80,
  ),
  _Spec(
    'Door lock jammed in the Block B office',
    'Block B',
    'maintenance',
    5,
    8 * _h,
    IncidentStatus.resolved,
    responder: 4,
    note: 'Replaced the lock cylinder',
    score: 80,
  ),
  _Spec(
    'Water dripping from the AC unit in the lobby',
    'Lobby',
    'hvac',
    6,
    5 * _h,
    IncidentStatus.resolved,
    responder: 2,
    note: 'Cleared the drain pipe',
    score: 80,
  ),
  _Spec(
    'Power outage in the east wing',
    'Block B',
    'electrical',
    0,
    2 * _h,
    IncidentStatus.inProgress,
    responder: 1,
    priority: Priority.critical,
    duplicates: 1,
    markPowerOutage: true,
    comment: 'Breaker panel checked, tracing the fault now',
  ),
  _Spec(
    'Broken window in the parking office',
    'Parking',
    'maintenance',
    1,
    3 * _h,
    IncidentStatus.inProgress,
    responder: 4,
    score: 70,
  ),
  _Spec(
    'Pipe burst under the cafeteria sink',
    'Cafeteria',
    'plumbing',
    6,
    75,
    IncidentStatus.inProgress,
    responder: 0,
    score: 80,
  ),
  _Spec(
    'Sink leaking in the Block A pantry',
    'Block A',
    'plumbing',
    0,
    40,
    IncidentStatus.accepted,
    responder: 0,
    repeats: 3,
  ),
  _Spec(
    'Suspicious bag left near the gate',
    'Parking',
    'security',
    2,
    _h,
    IncidentStatus.accepted,
    responder: 3,
    score: 90,
  ),
  _Spec(
    'Elevator stuck between floors',
    'Lobby',
    'maintenance',
    3,
    30,
    IncidentStatus.triaged,
    priority: Priority.high,
  ),
  _Spec(
    'Mouse spotted in the cafeteria storage',
    'Cafeteria',
    'cleaning',
    4,
    18,
    IncidentStatus.triaged,
    supporters: [1, 2],
  ),
  _Spec(
    'Projector not working in room 4',
    'Block A',
    'general',
    5,
    2 * _d + _h,
    IncidentStatus.cancelled,
  ),
  _Spec(
    'Whole floor is dark, power outage in the east wing',
    'Block B',
    'electrical',
    6,
    90,
    IncidentStatus.triaged,
    priority: Priority.critical,
    duplicateOfPowerOutage: true,
  ),
];
