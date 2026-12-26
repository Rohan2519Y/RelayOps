import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/services/incident_sweeper.dart';
import 'package:relayops_server/src/services/targets.dart';
import 'package:serverpod/serverpod.dart' show Session;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show Person, Team, throwsRelay;

void main() {
  group('Target times', () {
    final created = DateTime.now().subtract(const Duration(hours: 2));
    Incident incident(Priority priority) => Incident(
      workspaceId: 1,
      reporterMemberId: 1,
      title: 't',
      description: 't',
      rawText: 't',
      requiredSkills: [],
      photoUrls: [],
      priority: priority,
      createdAt: created,
      dueAt: Targets.dueAt(created, priority),
    );

    test('a higher priority means an earlier time', () {
      final raised = Targets.apply(incident(Priority.high), Priority.critical);
      expect(raised.dueAt, created.add(const Duration(hours: 1)));
      expect(raised.priority, Priority.critical);
    });

    test('a lower priority takes the alarm back', () {
      final late = incident(
        Priority.critical,
      ).copyWith(overdueAt: DateTime.now());
      expect(Targets.apply(late, Priority.critical).overdueAt, isNotNull);
      expect(Targets.apply(late, Priority.low).overdueAt, isNull);
    });
  });

  withServerpod(
    'Given a team',
    (sessionBuilder, endpoints) {
      late Session session;
      late Team team;

      setUp(() async {
        session = sessionBuilder.build();
        team = Team(sessionBuilder, endpoints);
        await team.create();
      });

      Future<List<Notice>> noticesOf(Person person) =>
          endpoints.notice.listNotices(person.session, team.workspaceId);
      Future<List<NoticeType>> typesOf(Person person) async => [
        for (final notice in await noticesOf(person)) notice.type,
      ];
      Future<int> unread(Person person) =>
          endpoints.notice.unreadCount(person.session, team.workspaceId);

      test('when a report is worked on then each step reaches the right '
          'people, and nobody hears about what they did themselves', () async {
        final worker = await team.responder();
        final incident = await team.report();
        final twin = await team.join();
        final repeated = await endpoints.incident.createIncident(
          twin.session,
          team.workspaceId,
          'Water leaking from the ceiling again',
          'Lobby',
        );
        expect(repeated.duplicateOfId, incident.id);
        expect(await typesOf(worker), [NoticeType.taskAssigned]);

        final id = (await team.taskOf(worker)).task.id!;
        final ws = team.workspaceId;
        await endpoints.task.acceptTask(worker.session, ws, id);
        await endpoints.task.startTask(worker.session, ws, id);
        await team.addProof(worker, incident.id!);
        await endpoints.task.resolveTask(worker.session, ws, id, 'New joint');

        final toVerify = (await noticesOf(team.admin)).single;
        expect(toVerify.type, NoticeType.toVerify);
        expect(toVerify.detail, 'New joint');
        expect(toVerify.title, incident.title);
        expect(toVerify.actorName, isNotEmpty);

        await endpoints.admin.verifyResolution(
          team.admin.session,
          ws,
          incident.id!,
        );
        const steps = [
          NoticeType.reportVerified,
          NoticeType.reportFixed,
          NoticeType.reportAccepted,
        ];
        expect(await typesOf(team.reporter), steps);
        // Their report was merged into the first one.
        expect(await typesOf(twin), steps);
        expect(await typesOf(worker), [
          NoticeType.workVerified,
          NoticeType.taskAssigned,
        ]);
        expect(await unread(team.admin), 1);
      });

      test('when work is sent back then the reason is included', () async {
        final worker = await team.responder();
        final incident = await team.report();
        final id = (await team.taskOf(worker)).task.id!;
        final ws = team.workspaceId;
        await endpoints.task.acceptTask(worker.session, ws, id);
        await endpoints.task.startTask(worker.session, ws, id);
        await team.addProof(worker, incident.id!);
        await endpoints.task.resolveTask(worker.session, ws, id, 'Done: dry');
        await endpoints.admin.rejectResolution(
          team.admin.session,
          ws,
          incident.id!,
          'Still wet: see photo',
        );
        final notice = (await noticesOf(worker)).first;
        expect(notice.type, NoticeType.workRejected);
        expect(notice.detail, 'Still wet: see photo');
      });

      test('when a comment has no assignee then the admins get it', () async {
        final incident = await team.report();
        expect(await typesOf(team.admin), [NoticeType.needsAssignment]);
        await endpoints.incident.addComment(
          team.reporter.session,
          team.workspaceId,
          incident.id!,
          'It is getting worse',
        );
        final first = (await noticesOf(team.admin)).first;
        expect(first.type, NoticeType.comment);
        expect(first.detail, 'It is getting worse');
        expect(await noticesOf(team.reporter), isEmpty);
      });

      test('when notices are read then only the caller\'s change', () async {
        await team.report();
        await team.report('Rooftop', 'Strange smell from the vent');
        final other = await team.join();
        final [newest, oldest] = await noticesOf(team.admin);
        Future<int> read(Person person, {int? id, int? upTo}) =>
            endpoints.notice.markRead(
              person.session,
              team.workspaceId,
              noticeId: id,
              upToId: upTo,
            );
        expect(await read(other, id: newest.id), 0);
        expect(await unread(team.admin), 2);
        expect(await read(team.admin, upTo: oldest.id), 1);
        expect(await read(team.admin, id: newest.id), 0);
        await expectLater(
          read(team.admin),
          throwsRelay(RelayErrorCode.invalidInput),
        );
        final page = await endpoints.notice.listNotices(
          team.admin.session,
          team.workspaceId,
          beforeId: newest.id,
        );
        expect(page.map((n) => n.id), [oldest.id]);
      });

      test('when someone is not a member then nothing is shown', () async {
        final outsider = Team(sessionBuilder, endpoints);
        await outsider.create();
        await expectLater(
          noticesOf(outsider.admin),
          throwsRelay(RelayErrorCode.notFound),
        );
      });

      test('when the target time passes then the admins and the assignee are '
          'told once', () async {
        final worker = await team.responder();
        final incident = await team.report();
        expect(
          incident.dueAt!.difference(incident.createdAt),
          Targets.within[incident.priority],
        );
        final id = (await team.taskOf(worker)).task.id!;
        await endpoints.task.acceptTask(worker.session, team.workspaceId, id);
        Future<DashboardSummary> dashboard() => endpoints.admin
            .dashboardSummary(team.admin.session, team.workspaceId);
        Future<List<Incident>> overdue(Person person) =>
            endpoints.incident.listIncidents(
              person.session,
              team.workspaceId,
              overdue: true,
            );

        await IncidentSweeper.sweep(session);
        expect(await typesOf(team.admin), isEmpty);
        expect((await dashboard()).overdue, 0);
        expect(await overdue(team.admin), isEmpty);

        final past = DateTime.now().subtract(const Duration(minutes: 1));
        await Incident.db.updateById(
          session,
          incident.id!,
          columnValues: (t) => [t.dueAt(past)],
        );
        await IncidentSweeper.sweep(session);
        await IncidentSweeper.sweep(session);

        expect(await typesOf(team.admin), [NoticeType.overdue]);
        expect((await typesOf(worker)).first, NoticeType.overdue);
        expect((await dashboard()).overdue, 1);
        expect((await overdue(team.admin)).single.id, incident.id);
        final timeline = (await team.detail(incident.id!)).timeline;
        expect(timeline.where((e) => e.eventType == 'overdue'), hasLength(1));
      });

      test('when notices are a month old then they are deleted', () async {
        await team.report();
        expect(await unread(team.admin), 1);
        await IncidentSweeper.sweep(
          session,
          now: DateTime.now().add(const Duration(days: 31)),
        );
        final left = await typesOf(team.admin);
        expect(left, isNot(contains(NoticeType.needsAssignment)));
      });

      test(
        'when a critical report comes in then the admins are told',
        () async {
          await team.responder(skills: ['first_aid']);
          final incident = await team.report('Lobby', 'A visitor fainted');
          expect(incident.priority, Priority.critical);
          expect(await typesOf(team.admin), [NoticeType.criticalReport]);
        },
      );

      test(
        'when notices are sent live then each reader gets only their own',
        () async {
          final worker = await team.responder();
          final stream = endpoints.workspaceStream.watchWorkspace(
            team.admin.session,
            team.workspaceId,
          );
          final seen = <WorkspaceEvent>[];
          final subscription = stream.listen(seen.add);
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await team.report();
          await team.report('Rooftop', 'A visitor fainted');
          await Future<void>.delayed(const Duration(milliseconds: 300));
          await subscription.cancel();

          expect(seen.map((e) => e.eventType), contains('task_assigned'));
          final sent = [for (final event in seen) ...?event.notices];
          // The worker's "new task" is not the admin's business.
          expect(sent.map((n) => n.memberId).toSet(), {team.admin.id});
          expect(sent.map((n) => n.type), contains(NoticeType.criticalReport));
          expect(await typesOf(worker), [NoticeType.taskAssigned]);
        },
      );
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
