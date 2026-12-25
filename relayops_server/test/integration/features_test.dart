import 'package:relayops_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show Person, Team, throwsRelay;

void main() {
  withServerpod('Given a team with reports', (sessionBuilder, endpoints) {
    late Team team;

    setUp(() async {
      team = Team(sessionBuilder, endpoints);
      await team.create();
    });

    Future<List<Incident>> list(
      Person who, {
      String? search,
      bool? oldestFirst,
      int? beforeId,
    }) => endpoints.incident.listIncidents(
      who.session,
      team.workspaceId,
      search: search,
      oldestFirst: oldestFirst,
      beforeId: beforeId,
    );

    test(
      'when opening a workspace then each role gets its first screen',
      () async {
        final worker = await team.responder(zone: 'Rooftop');
        final incident = await team.report(
          'Lobby',
          'Water leaking from the ceiling',
        );

        final admin = await endpoints.workspace.openWorkspace(
          team.admin.session,
          team.workspaceId,
        );
        expect(admin.summary.role, MemberRole.admin);
        expect(admin.incidents!.map((i) => i.id), [incident.id]);
        expect(admin.dashboard, isNotNull);
        expect(admin.metadata, isNotNull);
        expect(admin.tasks, isNull);

        final reporter = await endpoints.workspace.openWorkspace(
          team.reporter.session,
          team.workspaceId,
        );
        expect(reporter.summary.role, MemberRole.reporter);
        expect(reporter.incidents!.map((i) => i.id), [incident.id]);
        expect(reporter.dashboard, isNull);
        expect(reporter.tasks, isNull);

        final responder = await endpoints.workspace.openWorkspace(
          worker.session,
          team.workspaceId,
        );
        expect(responder.summary.role, MemberRole.responder);
        expect(responder.tasks, isNotNull);
        expect(responder.profile, isNotNull);
        expect(responder.zones, isNotEmpty);
        expect(responder.incidents, isNull);
        expect(responder.dashboard, isNull);
      },
    );

    test('when searching then only matching reports come back', () async {
      final leak = await team.report('Lobby', 'Water leaking from the ceiling');
      await team.report('Parking', 'Broken lamp near gate 100%');

      final found = await list(team.admin, search: 'LEAKING');
      expect(found.map((i) => i.id), [leak.id]);
      expect(await list(team.admin, search: '100%'), hasLength(1));
      expect(await list(team.admin, search: '%'), hasLength(1));
      expect(await list(team.admin, search: '   '), hasLength(2));
    });

    test('when sorted oldest first then paging follows the order', () async {
      final first = await team.report('Lobby', 'Water leaking in lobby');
      final second = await team.report('Parking', 'Broken lamp at gate');

      final oldest = await list(team.admin, oldestFirst: true);
      expect(oldest.map((i) => i.id), [first.id, second.id]);
      final next = await list(
        team.admin,
        oldestFirst: true,
        beforeId: first.id,
      );
      expect(next.map((i) => i.id), [second.id]);
      expect((await list(team.admin)).first.id, second.id);
    });

    test('when commenting then everyone who sees it reads it', () async {
      final incident = await team.report();

      await endpoints.incident.addComment(
        team.reporter.session,
        team.workspaceId,
        incident.id!,
        'It is getting worse',
      );

      final detail = await team.detail(incident.id!);
      final comment = detail.timeline.last;
      expect(comment.eventType, 'comment');
      expect(comment.message, 'It is getting worse');
      expect(detail.canComment, isTrue);
      await expectLater(
        endpoints.incident.addComment(
          team.reporter.session,
          team.workspaceId,
          incident.id!,
          '   ',
        ),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });

    test('when a stranger comments then it is not found', () async {
      final incident = await team.report();
      final other = await team.join();

      await expectLater(
        endpoints.incident.addComment(
          other.session,
          team.workspaceId,
          incident.id!,
          'Hello',
        ),
        throwsRelay(RelayErrorCode.notFound),
      );
    });

    test(
      'when an admin reopens a verified report it is assigned again',
      () async {
        final worker = await team.responder();
        final id = (await team.report()).id!;
        final ws = team.workspaceId;
        final task = (await team.taskOf(worker)).task.id!;
        await endpoints.task.acceptTask(worker.session, ws, task);
        await endpoints.task.startTask(worker.session, ws, task);
        await team.addProof(worker, id);
        await endpoints.task.resolveTask(worker.session, ws, task, 'Fixed it');
        await endpoints.admin.verifyResolution(team.admin.session, ws, id);
        expect((await team.detail(id)).canReopen, isTrue);
        expect((await team.detail(id, team.reporter)).canReopen, isFalse);

        await expectLater(
          endpoints.admin.reopenIncident(
            team.reporter.session,
            ws,
            id,
            'again',
          ),
          throwsRelay(RelayErrorCode.forbidden),
        );
        await endpoints.admin.reopenIncident(
          team.admin.session,
          ws,
          id,
          'It leaks again',
        );

        final detail = await team.detail(id);
        expect(detail.incident.status, IncidentStatus.assigned);
        expect(detail.incident.assignedMemberId, worker.id);
        expect(detail.timeline.any((e) => e.eventType == 'reopened'), isTrue);
        expect(await team.activeTasks(worker), 1);
      },
    );

    test('when an admin reopens a cancelled report it is queued', () async {
      final incident = await team.report();
      await endpoints.incident.cancelIncident(
        team.reporter.session,
        team.workspaceId,
        incident.id!,
      );

      await endpoints.admin.reopenIncident(
        team.admin.session,
        team.workspaceId,
        incident.id!,
        'Cancelled by mistake',
      );

      final detail = await team.detail(incident.id!);
      expect(detail.incident.status, IncidentStatus.triaged);
      expect(detail.incident.needsManualAssignment, isTrue);
    });

    test('when reopening a report still open then it conflicts', () async {
      final incident = await team.report();

      await expectLater(
        endpoints.admin.reopenIncident(
          team.admin.session,
          team.workspaceId,
          incident.id!,
          'Why not',
        ),
        throwsRelay(RelayErrorCode.conflict),
      );
    });

    test(
      'when reports are resolved then the dashboard averages them',
      () async {
        final ws = team.workspaceId;
        Future<DashboardSummary> summary() =>
            endpoints.admin.dashboardSummary(team.admin.session, ws);
        expect((await summary()).averageResolveSeconds, isNull);
        expect((await summary()).averageAssignSeconds, isNull);

        final worker = await team.responder();
        final id = (await team.report()).id!;
        // Nobody can do electrical work, so this one waits for an admin.
        final waiting = await team.report(
          'Parking',
          'Fire and smoke from the electrical panel',
        );
        final open = await summary();
        expect(open.open, 2);
        expect(open.toVerify, 0);
        expect(waiting.needsManualAssignment, isTrue);
        expect(waiting.priority, Priority.critical);
        expect(open.needsAssignment, 1);
        expect(open.critical, 1);

        final task = (await team.taskOf(worker)).task.id!;
        await endpoints.task.acceptTask(worker.session, ws, task);
        await endpoints.task.startTask(worker.session, ws, task);
        await team.addProof(worker, id);
        await endpoints.task.resolveTask(worker.session, ws, task, 'Fixed it');

        final after = await summary();
        expect(after.open, 1);
        expect(after.toVerify, 1);
        expect(after.averageAssignSeconds, inInclusiveRange(0, 60));
        expect(after.averageResolveSeconds, inInclusiveRange(0, 60));
        expect(after.toVerify, 1);
      },
    );

    test('when resetting an ordinary workspace then it is refused', () async {
      final ws = team.workspaceId;
      expect(
        await endpoints.admin.isDemoWorkspace(team.admin.session, ws),
        isFalse,
      );
      await expectLater(
        endpoints.admin.resetDemo(team.admin.session, ws),
        throwsRelay(RelayErrorCode.forbidden),
      );
      await expectLater(
        endpoints.admin.resetDemo(team.reporter.session, ws),
        throwsRelay(RelayErrorCode.forbidden),
      );
    });

    test(
      'when a report is resolved then analytics count it per day and responder',
      () async {
        final worker = await team.responder(zone: 'Lobby');
        final leak = await team.report(
          'Lobby',
          'Water leaking from the ceiling',
        );
        await team.report('Parking', 'Broken lamp near the gate');
        final task = (await team.taskOf(worker)).task.id!;
        final ws = team.workspaceId;
        await endpoints.task.acceptTask(worker.session, ws, task);
        await endpoints.task.startTask(worker.session, ws, task);
        await team.addProof(worker, leak.id!);
        await endpoints.task.resolveTask(worker.session, ws, task, 'Fixed it');

        final summary = await endpoints.admin.analytics(
          team.admin.session,
          ws,
          7,
        );

        expect(summary.reported, 2);
        expect(summary.resolved, 1);
        expect(summary.days.last.reported, 2);
        expect(summary.days.last.resolved, 1);
        expect(summary.days.take(6).every((d) => d.reported == 0), isTrue);
        expect(summary.averageResolveSeconds, isNotNull);
        expect(summary.averageResolveSeconds, lessThan(60));
        expect(summary.responders, hasLength(1));
        expect(summary.responders.single.count, 1);
        expect(
          summary.categories.map((c) => c.count).fold(0, (a, b) => a + b),
          2,
        );
      },
    );

    test(
      'when a cached admin is demoted then the next admin call is refused',
      () async {
        final ws = team.workspaceId;
        final person = await team.join();
        await endpoints.member.updateMemberRole(
          team.admin.session,
          ws,
          person.id,
          MemberRole.admin,
        );
        // Puts the admin membership in the server cache.
        await endpoints.admin.dashboardSummary(person.session, ws);
        await endpoints.admin.dashboardSummary(person.session, ws);

        await endpoints.member.updateMemberRole(
          team.admin.session,
          ws,
          person.id,
          MemberRole.reporter,
        );

        await expectLater(
          endpoints.admin.dashboardSummary(person.session, ws),
          throwsRelay(RelayErrorCode.forbidden),
        );
        expect(
          (await endpoints.member.myProfile(person.session, ws)).role,
          MemberRole.reporter,
        );
      },
    );

    test('when asking for analytics then admins see the counts', () async {
      await team.report('Lobby', 'Water leaking from the ceiling');
      await team.report('Parking', 'Broken lamp near the gate');

      final summary = await endpoints.admin.analytics(
        team.admin.session,
        team.workspaceId,
        7,
      );

      expect(summary.days, hasLength(7));
      expect(summary.reported, 2);
      expect(summary.resolved, 0);
      expect(summary.days.last.reported, 2);
      expect(summary.categories, isNotEmpty);
      await team.report('Parking', 'Water pipe burst near the ramp');
      final zones = (await endpoints.admin.analytics(
        team.admin.session,
        team.workspaceId,
        7,
      )).zones;
      expect(
        [for (final z in zones) (z.name, z.count)],
        [('Parking', 2), ('Lobby', 1)],
      );
      await expectLater(
        endpoints.admin.analytics(
          team.reporter.session,
          team.workspaceId,
          7,
        ),
        throwsRelay(RelayErrorCode.forbidden),
      );
    });
  });
}
