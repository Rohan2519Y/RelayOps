import 'dart:async';
import 'dart:typed_data';

import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/services/assignment_rules.dart';
import 'package:relayops_server/src/services/duplicate_rules.dart';
import 'package:relayops_server/src/services/escalation_service.dart';
import 'package:relayops_server/src/services/incident_state_machine.dart';
import 'package:serverpod/serverpod.dart' show Constant, Uuid;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

var _userCount = 0;

/// A new user per call, so that rate limits never leak between tests.
TestSessionBuilder signedIn(TestSessionBuilder builder) {
  _userCount++;
  final id =
      '00000000-0000-4000-b000-${_userCount.toString().padLeft(12, '0')}';
  return builder.copyWith(
    authentication: AuthenticationOverride.authenticationInfo(id, {}),
  );
}

Matcher throwsRelay(RelayErrorCode code) =>
    throwsA(isA<RelayException>().having((e) => e.code, 'code', code));

typedef Person = ({TestSessionBuilder session, int id});

/// A facility workspace with an admin and a reporter.
class Team {
  Team(this.sessions, this.endpoints);

  final TestSessionBuilder sessions;
  final TestEndpoints endpoints;
  late Person admin, reporter;
  late int workspaceId;
  late String inviteCode;

  Future<void> create() async {
    final user = signedIn(sessions);
    final created = await endpoints.workspace.createWorkspace(
      user,
      'Depot',
      'facility',
    );
    admin = (session: user, id: created.memberId);
    workspaceId = created.workspaceId;
    inviteCode = created.inviteCode!;
    reporter = await join();
  }

  Future<Person> join() async {
    final user = signedIn(sessions);
    final joined = await endpoints.workspace.joinWorkspace(user, inviteCode);
    return (session: user, id: joined.memberId);
  }

  Future<Person> responder({
    List<String> skills = const ['plumbing'],
    String? zone,
  }) async {
    final person = await join();
    await endpoints.member.updateMemberRole(
      admin.session,
      workspaceId,
      person.id,
      MemberRole.responder,
    );
    await endpoints.member.updateMemberSkills(
      admin.session,
      workspaceId,
      person.id,
      skills,
    );
    await endpoints.member.setMyZone(person.session, workspaceId, zone);
    await endpoints.member.setMyAvailability(
      person.session,
      workspaceId,
      Availability.available,
    );
    return person;
  }

  Future<Incident> report([
    String zone = 'Lobby',
    String text = 'Water leaking from the ceiling',
  ]) => endpoints.incident.createIncident(
    reporter.session,
    workspaceId,
    text,
    zone,
  );

  Future<IncidentDetail> detail(int incidentId, [Person? by]) => endpoints
      .incident
      .getIncident((by ?? admin).session, workspaceId, incidentId);

  Future<TaskItem> taskOf(Person person) async =>
      (await endpoints.task.myTasks(person.session, workspaceId)).single;

  Future<void> addProof(Person person, int incidentId) async {
    final photo = ByteData.sublistView(
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2]),
    );
    final permission = await endpoints.upload.getProofUploadDescription(
      person.session,
      workspaceId,
      incidentId,
      photo.lengthInBytes,
    );
    await sessions.build().storage.storeFile(
      storageId: 'private',
      path: permission.path,
      byteData: photo,
    );
    await endpoints.upload.verifyProofUpload(
      person.session,
      workspaceId,
      incidentId,
      permission.path,
    );
  }

  Future<int> activeTasks(Person person) async =>
      (await WorkspaceMember.db.findById(
        sessions.build(),
        person.id,
      ))!.activeTaskCount;
}

WorkspaceMember member(
  int id, {
  List<String> skills = const ['plumbing'],
  String? zone,
  int tasks = 0,
}) => WorkspaceMember(
  id: id,
  workspaceId: 1,
  authUserId: const Uuid().v4obj(),
  displayName: 'R$id',
  role: MemberRole.responder,
  skills: skills,
  zone: zone,
  activeTaskCount: tasks,
);

void main() {
  group('State machine', () {
    test('allows the working path and the ways back', () {
      for (final (from, to) in [
        (IncidentStatus.reported, IncidentStatus.triaged),
        (IncidentStatus.triaged, IncidentStatus.assigned),
        (IncidentStatus.assigned, IncidentStatus.accepted),
        (IncidentStatus.assigned, IncidentStatus.triaged),
        (IncidentStatus.accepted, IncidentStatus.inProgress),
        (IncidentStatus.inProgress, IncidentStatus.resolved),
        (IncidentStatus.resolved, IncidentStatus.verified),
        (IncidentStatus.resolved, IncidentStatus.inProgress),
        (IncidentStatus.verified, IncidentStatus.triaged),
        (IncidentStatus.cancelled, IncidentStatus.triaged),
      ]) {
        expect(IncidentStateMachine.isAllowed(from, to), isTrue);
      }
    });

    test('refuses skipping steps and leaving a final state', () {
      for (final (from, to) in [
        (IncidentStatus.triaged, IncidentStatus.resolved),
        (IncidentStatus.assigned, IncidentStatus.inProgress),
        (IncidentStatus.resolved, IncidentStatus.cancelled),
        (IncidentStatus.verified, IncidentStatus.inProgress),
        (IncidentStatus.cancelled, IncidentStatus.verified),
      ]) {
        expect(IncidentStateMachine.isAllowed(from, to), isFalse);
      }
    });
  });

  group('Assignment scoring', () {
    Incident incident([List<String> skills = const ['plumbing']]) => Incident(
      workspaceId: 1,
      reporterMemberId: 1,
      title: 't',
      description: 't',
      rawText: 't',
      zoneName: 'Lobby',
      requiredSkills: skills,
      photoUrls: [],
    );

    test('adds skill, zone and free-time parts', () {
      final ranked = rankResponders(incident(), [
        member(1, zone: 'Lobby'),
        member(2, zone: 'Roof', tasks: 5),
      ]);

      expect(ranked.map((f) => f.score), [100, 50]);
      expect(
        assignmentReason(ranked.first, incident()),
        'skill match 100%, same zone, 0 active tasks',
      );
    });

    test('ties go to fewer tasks, then the longest idle', () {
      final ranked = rankResponders(
        incident(),
        [member(1), member(2)],
        idleSince: {1: DateTime(2026, 2), 2: DateTime(2026, 1)},
      );

      expect(ranked.first.member.id, 2);
    });

    test('partial skills count only when nobody has them all', () {
      final need = incident(['plumbing', 'electrical']);
      final half = member(1, zone: 'Lobby');
      final full = member(2, skills: ['plumbing', 'electrical'], tasks: 4);
      final none = member(3, skills: ['cleaning']);

      expect(
        eligible(
          rankResponders(need, [half, full, none]),
        ).map((f) => f.member.id),
        [2],
      );
      final relaxed = eligible(rankResponders(need, [half, none]));
      expect(relaxed.single.score, 50 * 0.5 * 0.6 + 20 + 30);
      expect(assignmentReason(relaxed.single, need), contains('partial'));
    });
  });

  group('Duplicate rules', () {
    test('similar words match, different ones do not', () {
      expect(
        textSimilarity('Broken chair in the hall', 'chair broken in hall'),
        1,
      );
      expect(textSimilarity('Broken chair', 'Lost wallet'), 0);
    });

    test('general reports need similar words', () {
      bool same(List<String> skills) => looksSame(
        text: 'Broken chair',
        skills: skills,
        otherText: 'Lost wallet',
        otherSkills: skills,
      );

      expect(same([]), isFalse);
      expect(same(['plumbing']), isTrue);
    });
  });

  withServerpod('Given a team', (sessionBuilder, endpoints) {
    late Team team;

    setUp(() async {
      team = Team(sessionBuilder, endpoints);
      await team.create();
    });

    test('when reported then the best responder gets it with why', () async {
      await team.responder(zone: 'Rooftop');
      final near = await team.responder(zone: 'Lobby');

      final incident = await team.report();

      expect(incident.status, IncidentStatus.assigned);
      expect(incident.assignedMemberId, near.id);
      final detail = await team.detail(incident.id!);
      expect(detail.task!.assignmentScore, 100);
      expect(
        detail.timeline.last.message,
        endsWith('skill match 100%, same zone, 0 active tasks'),
      );
      expect(await team.activeTasks(near), 1);
    });

    test('when worked through then it ends verified', () async {
      final worker = await team.responder();
      final id = (await team.report()).id!;
      final task = (await team.taskOf(worker)).task.id!;
      final ws = team.workspaceId;

      await endpoints.task.acceptTask(worker.session, ws, task);
      await endpoints.task.startTask(worker.session, ws, task);
      await expectLater(
        endpoints.task.resolveTask(worker.session, ws, task, 'Fixed it'),
        throwsRelay(RelayErrorCode.invalidInput),
      );
      await team.addProof(worker, id);
      await endpoints.task.resolveTask(worker.session, ws, task, 'Fixed it');
      expect(await team.activeTasks(worker), 0);

      await endpoints.admin.rejectResolution(
        team.admin.session,
        ws,
        id,
        'Still dripping',
      );
      expect(
        (await team.detail(id)).incident.status,
        IncidentStatus.inProgress,
      );
      expect(await team.activeTasks(worker), 1);

      await endpoints.task.resolveTask(worker.session, ws, task, 'Tightened');
      await endpoints.admin.verifyResolution(team.admin.session, ws, id);

      final detail = await team.detail(id);
      expect(detail.incident.status, IncidentStatus.verified);
      expect(detail.proofCount, 1);
      expect(detail.resolutionNote, 'Tightened');
      final photo = await endpoints.upload.getProofPhoto(
        team.reporter.session,
        ws,
        id,
        0,
      );
      expect(photo.lengthInBytes, 6);
    });

    test('when declined then the next one gets it', () async {
      final first = await team.responder(zone: 'Lobby');
      final second = await team.responder();
      final id = (await team.report()).id!;
      final task = (await team.taskOf(first)).task.id!;

      await endpoints.task.declineTask(
        first.session,
        team.workspaceId,
        task,
        'Off site',
      );

      final detail = await team.detail(id);
      expect(detail.incident.assignedMemberId, second.id);
      expect(await team.activeTasks(first), 0);
      // Declining removes access.
      await expectLater(
        team.detail(id, first),
        throwsRelay(RelayErrorCode.notFound),
      );
    });

    test('when nobody accepts three times then it is escalated', () async {
      for (var i = 0; i < 4; i++) {
        await team.responder();
      }
      final id = (await team.report()).id!;
      final session = sessionBuilder.build();
      final later = DateTime.now().add(const Duration(minutes: 4));

      for (var i = 0; i < 3; i++) {
        final task = (await Task.db.findFirstRow(
          session,
          where: (t) =>
              t.incidentId.equals(id) & t.status.equals(TaskStatus.pending),
        ))!;
        // Calling twice must change nothing more.
        await EscalationService.timeOut(session, task.id!, now: later);
        await EscalationService.timeOut(session, task.id!, now: later);
      }

      final incident = (await team.detail(id)).incident;
      expect(incident.status, IncidentStatus.triaged);
      expect(incident.needsManualAssignment, isTrue);
      expect(incident.priority, Priority.critical);
      expect(await Task.db.count(session), 3);
    });

    test('when accepted in time then escalation changes nothing', () async {
      final worker = await team.responder();
      final id = (await team.report()).id!;
      final task = (await team.taskOf(worker)).task.id!;
      await endpoints.task.acceptTask(worker.session, team.workspaceId, task);

      await EscalationService.timeOut(
        sessionBuilder.build(),
        task,
        now: DateTime.now().add(const Duration(minutes: 4)),
      );

      expect((await team.detail(id)).incident.status, IncidentStatus.accepted);
    });

    test('when reported twice then it is merged, and can be undone', () async {
      await team.responder();
      final first = await team.report();
      final again = await team.report();
      final ws = team.workspaceId;

      expect(again.duplicateOfId, first.id);
      expect(again.status, IncidentStatus.triaged);
      expect((await team.detail(first.id!)).incident.duplicateCount, 1);
      expect(await Task.db.count(sessionBuilder.build()), 1);

      await endpoints.admin.unmergeDuplicate(
        team.admin.session,
        ws,
        again.id!,
      );

      final detail = await team.detail(again.id!);
      expect(detail.incident.duplicateOfId, isNull);
      expect(detail.incident.status, IncidentStatus.assigned);
      expect((await team.detail(first.id!)).incident.duplicateCount, 0);
    });

    test('when the original is cancelled its repeat stands alone', () async {
      await team.responder();
      final first = await team.report();
      final again = await team.report();

      await endpoints.incident.cancelIncident(
        team.admin.session,
        team.workspaceId,
        first.id!,
      );

      expect(
        (await team.detail(again.id!)).incident.status,
        IncidentStatus.assigned,
      );
    });

    test('when nobody is available an admin assigns by hand', () async {
      final worker = await team.responder(skills: ['cleaning']);
      final id = (await team.report()).id!;
      final ws = team.workspaceId;
      final summary = await endpoints.admin.dashboardSummary(
        team.admin.session,
        ws,
      );
      expect(summary.needsAssignment, 1);
      final candidates = await endpoints.admin.listCandidates(
        team.admin.session,
        ws,
        id,
      );
      expect(candidates.single.skillMatch, 0);

      await endpoints.admin.assignManually(
        team.admin.session,
        ws,
        id,
        worker.id,
      );

      final detail = await team.detail(id);
      expect(detail.incident.status, IncidentStatus.assigned);
      expect(detail.incident.needsManualAssignment, isFalse);
      expect(detail.task!.assignedByMemberId, team.admin.id);
    });

    test('when triage is corrected it is assigned again', () async {
      final cleaner = await team.responder(skills: ['cleaning']);
      final id = (await team.report()).id!;

      await endpoints.admin.updateTriage(
        team.admin.session,
        team.workspaceId,
        id,
        'cleaning',
        Priority.low,
        'Lobby',
      );

      final incident = (await team.detail(id)).incident;
      expect(incident.triageSource, TriageSource.manual);
      expect(incident.assignedMemberId, cleaner.id);
    });

    test('when a responder has over 500 old tasks they see them all', () async {
      final worker = await team.responder(zone: 'Lobby');
      final colleague = await team.responder();
      final session = sessionBuilder.build();
      final first = await team.report();
      final task = (await team.taskOf(worker)).task;
      final many = await Incident.db.insert(session, [
        for (var i = 0; i < 510; i++)
          first.copyWith(id: null, title: 'Old report $i'),
      ]);
      await Task.db.insert(session, [
        for (final incident in many)
          task.copyWith(
            id: null,
            incidentId: incident.id!,
            status: TaskStatus.completed,
          ),
      ]);

      Future<List<Incident>> oldest(Person who) =>
          endpoints.incident.listIncidents(
            who.session,
            team.workspaceId,
            oldestFirst: true,
          );
      expect((await oldest(worker)).first.id, first.id);
      expect(await oldest(colleague), isEmpty);

      // Losing the task takes the report off the list.
      await endpoints.task.declineTask(
        worker.session,
        team.workspaceId,
        task.id!,
        'On leave',
      );
      expect((await oldest(worker)).first.id, many.first.id);
      expect((await oldest(colleague)).single.id, first.id);
    });

    test('when a responder is demoted their work moves on', () async {
      final first = await team.responder(zone: 'Lobby');
      final second = await team.responder();
      final id = (await team.report()).id!;

      await endpoints.member.updateMemberRole(
        team.admin.session,
        team.workspaceId,
        first.id,
        MemberRole.reporter,
      );

      expect((await team.detail(id)).incident.assignedMemberId, second.id);
    });

    test('when the last admin steps down it is refused', () async {
      await expectLater(
        endpoints.member.updateMemberRole(
          team.admin.session,
          team.workspaceId,
          team.admin.id,
          MemberRole.reporter,
        ),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });

    test('when others act on a task or admin call it is refused', () async {
      final worker = await team.responder(zone: 'Lobby');
      final colleague = await team.responder();
      final id = (await team.report()).id!;
      final task = (await team.taskOf(worker)).task.id!;
      final ws = team.workspaceId;
      final outsider = Team(sessionBuilder, endpoints);
      await outsider.create();

      await expectLater(
        endpoints.task.acceptTask(colleague.session, ws, task),
        throwsRelay(RelayErrorCode.notFound),
      );
      expect(await endpoints.task.myTasks(colleague.session, ws), isEmpty);

      final forbidden = <Future<Object?> Function()>[
        for (final who in [team.reporter.session, worker.session]) ...[
          () => endpoints.admin.dashboardSummary(who, ws),
          () => endpoints.admin.assignManually(who, ws, id, colleague.id),
          () => endpoints.admin.verifyResolution(who, ws, id),
          () => endpoints.member.listMembers(who, ws),
          () => endpoints.member.updateMemberRole(
            who,
            ws,
            colleague.id,
            MemberRole.admin,
          ),
        ],
        () => endpoints.task.acceptTask(team.admin.session, ws, task),
      ];
      for (final call in forbidden) {
        await expectLater(call(), throwsRelay(RelayErrorCode.forbidden));
      }

      final outside = outsider.admin.session;
      final hidden = <Future<Object?> Function()>[
        () => endpoints.admin.dashboardSummary(outside, ws),
        () => endpoints.member.listMembers(outside, ws),
        () => endpoints.member.myProfile(outside, ws),
        () => endpoints.task.myTasks(outside, ws),
        // Real ids, asked for through the outsider's own workspace.
        () => endpoints.admin.listCandidates(outside, outsider.workspaceId, id),
        () => endpoints.admin.assignManually(
          outside,
          outsider.workspaceId,
          id,
          worker.id,
        ),
        () => endpoints.member.updateMemberSkills(
          outside,
          outsider.workspaceId,
          worker.id,
          [],
        ),
        () => endpoints.workspaceStream.watchWorkspace(outside, ws).first,
      ];
      for (final call in hidden) {
        await expectLater(call(), throwsRelay(RelayErrorCode.notFound));
      }
    });

    test('when watching then each person hears only their own', () async {
      final worker = await team.responder();
      final other = await team.join();

      Future<List<WorkspaceEvent>> watch(Person person) async {
        final events = <WorkspaceEvent>[];
        final connected = Completer<void>();
        final subscription = endpoints.workspaceStream
            .watchWorkspace(person.session, team.workspaceId)
            .listen((event) {
              events.add(event);
              if (!connected.isCompleted) connected.complete();
            });
        addTearDown(subscription.cancel);
        await connected.future;
        return events;
      }

      final admin = await watch(team.admin);
      final responder = await watch(worker);
      final stranger = await watch(other);

      await team.report();
      await Future<void>.delayed(const Duration(milliseconds: 500));

      List<String> types(List<WorkspaceEvent> events) => [
        for (final event in events) event.eventType,
      ];
      expect(types(admin), [
        'connected',
        'incident_created',
        'incident_triaged',
        'task_assigned',
      ]);
      expect(types(responder), ['connected', 'task_assigned', 'notice']);
      expect(types(stranger), ['connected']);

      // The admin's screen can show the report from the event alone. The
      // responder may lose the task again, so gets only a hint.
      expect(admin.last.incident!.status, IncidentStatus.assigned);
      expect(admin.last.incident!.assignedMemberId, worker.id);
      expect(responder[1].incident, isNull);
      expect(responder[1].incidentId, admin.last.incidentId);
    });

    test('when connecting then it says whether anything changed', () async {
      Future<bool?> changed(DateTime? since) async =>
          (await endpoints.workspaceStream
                  .watchWorkspace(
                    team.admin.session,
                    team.workspaceId,
                    since: since,
                  )
                  .first)
              .changed;

      expect(await changed(null), isTrue);
      expect(await changed(DateTime.now()), isFalse);
      final before = DateTime.now();
      await team.report();
      expect(await changed(before), isTrue);
    });

    test('when a comment is added then no unlocked copy is sent', () async {
      final incident = await team.report();
      final events = <WorkspaceEvent>[];
      final connected = Completer<void>();
      final subscription = endpoints.workspaceStream
          .watchWorkspace(team.admin.session, team.workspaceId)
          .listen((event) {
            events.add(event);
            if (!connected.isCompleted) connected.complete();
          });
      addTearDown(subscription.cancel);
      await connected.future;

      await endpoints.incident.addComment(
        team.admin.session,
        team.workspaceId,
        incident.id!,
        'On my way',
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));

      expect(events.last.eventType, 'comment_added');
      expect(events.last.incidentId, incident.id);
      expect(events.last.incident, isNull);
    });
  });

  withServerpod(
    'Given reports at the same moment',
    (sessionBuilder, endpoints) {
      late Team team;

      setUp(() async {
        team = Team(sessionBuilder, endpoints);
        await team.create();
      });

      tearDown(() async {
        await RateLimit.db.deleteWhere(
          sessionBuilder.build(),
          where: (_) => Constant.bool(true),
        );
        await Workspace.db.deleteWhere(
          sessionBuilder.build(),
          where: (_) => Constant.bool(true),
        );
      });

      test('when two need one responder the count stays right', () async {
        final worker = await team.responder();

        final results = await Future.wait([
          team.report('Lobby'),
          team.report('Rooftop'),
          team.report('Parking'),
        ]);

        expect(results.map((i) => i.assignedMemberId).toSet(), {worker.id});
        expect(await team.activeTasks(worker), 3);
        expect(await Task.db.count(sessionBuilder.build()), 3);
      });

      test('when the same problem arrives twice one is original', () async {
        await team.responder();

        final results = await Future.wait([
          for (var i = 0; i < 4; i++) team.report(),
        ]);

        final originals = results.where((i) => i.duplicateOfId == null);
        expect(originals, hasLength(1));
        expect(await Task.db.count(sessionBuilder.build()), 1);
        final original = await team.detail(originals.single.id!);
        expect(original.incident.duplicateCount, 3);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
