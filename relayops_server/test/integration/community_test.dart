import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/services/repeats.dart';
import 'package:relayops_server/src/services/support_service.dart';
import 'package:serverpod/serverpod.dart' show Session;
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show Person, Team, throwsRelay;

void main() {
  test('Many people never make a report critical', () {
    expect(SupportService.raised(Priority.low), Priority.medium);
    expect(SupportService.raised(Priority.medium), Priority.high);
    expect(SupportService.raised(Priority.high), Priority.high);
    expect(SupportService.raised(Priority.critical), Priority.critical);
  });

  test('A repeat is news at the third report, then at every fifth', () {
    expect([for (var n = 1; n <= 15; n++) n].where(Repeats.isNews), [
      3,
      5,
      10,
      15,
    ]);
  });

  withServerpod('Given a team', (sessionBuilder, endpoints) {
    late Session session;
    late Team team;
    late int ws;

    setUp(() async {
      session = sessionBuilder.build();
      team = Team(sessionBuilder, endpoints);
      await team.create();
      ws = team.workspaceId;
    });

    Future<List<NearbyProblem>> nearby(Person person, [String? zone]) =>
        endpoints.incident.listNearby(person.session, ws, zone ?? 'Lobby');
    Future<int> meToo(Person person, Incident incident) =>
        endpoints.incident.supportIncident(person.session, ws, incident.id!);
    Future<List<Notice>> noticesOf(Person person) =>
        endpoints.notice.listNotices(person.session, ws);

    /// A verified report, worked on by [worker].
    Future<Incident> fixed(Person worker, [Incident? known]) async {
      final incident = known ?? await team.report();
      final id = (await team.taskOf(worker)).task.id!;
      await endpoints.task.acceptTask(worker.session, ws, id);
      await endpoints.task.startTask(worker.session, ws, id);
      await team.addProof(worker, incident.id!);
      await endpoints.task.resolveTask(worker.session, ws, id, 'New joint');
      await endpoints.admin.verifyResolution(
        team.admin.session,
        ws,
        incident.id!,
      );
      return incident;
    }

    group('Me too:', () {
      test('others see the problem, its reporter does not', () async {
        final incident = await team.report();
        final other = await team.join();
        final found = (await nearby(other)).single;
        expect(found.incidentId, incident.id);
        expect((found.people, found.joined), (1, false));
        expect(await nearby(team.reporter), isEmpty);
        expect(await nearby(other, 'Parking'), isEmpty);
      });

      test('it counts each person once', () async {
        final incident = await team.report();
        final other = await team.join();
        expect(await meToo(other, incident), 2);
        expect(await meToo(other, incident), 2);
        expect(await meToo(team.reporter, incident), 2);
        final found = (await nearby(other)).single;
        expect((found.people, found.joined), (2, true));
        final detail = await team.detail(incident.id!);
        expect(detail.incident.supportCount, 1);
        expect(
          detail.timeline.where((e) => e.eventType == 'supported'),
          hasLength(1),
        );
      });

      test('the third person raises the priority and shortens the time, '
          'once', () async {
        final incident = await team.report('Parking', 'Trash everywhere');
        expect(incident.priority, Priority.low);
        for (var i = 0; i < 2; i++) {
          await meToo(await team.join(), incident);
        }
        expect(
          (await team.detail(incident.id!)).incident.priority,
          Priority.low,
        );
        for (var i = 0; i < 2; i++) {
          await meToo(await team.join(), incident);
        }
        final detail = await team.detail(incident.id!);
        expect(detail.incident.priority, Priority.medium);
        expect(detail.incident.dueAt!.isBefore(incident.dueAt!), isTrue);
        expect(
          detail.timeline.where((e) => e.eventType == 'priority_raised'),
          hasLength(1),
        );
      });

      test('they hear when it is fixed but cannot open the report', () async {
        final worker = await team.responder();
        final incident = await team.report();
        final other = await team.join();
        await meToo(other, incident);
        await fixed(worker, incident);
        final notices = await noticesOf(other);
        expect(
          [for (final n in notices) n.type],
          [
            NoticeType.reportVerified,
            NoticeType.reportFixed,
            NoticeType.reportAccepted,
          ],
        );
        expect(notices.every((n) => !n.canOpen), isTrue);
        await expectLater(
          team.detail(incident.id!, other),
          throwsRelay(RelayErrorCode.notFound),
        );
        expect(
          (await noticesOf(team.reporter)).every((n) => n.canOpen),
          isTrue,
        );
      });

      test('someone whose report was merged is sent to their own', () async {
        final worker = await team.responder();
        final incident = await team.report();
        final twin = await team.join();
        final own = await endpoints.incident.createIncident(
          twin.session,
          ws,
          'Water leaking from the ceiling again',
          'Lobby',
        );
        expect(own.duplicateOfId, incident.id);
        expect(await nearby(twin), isEmpty);
        await fixed(worker, incident);
        for (final notice in await noticesOf(twin)) {
          expect((notice.incidentId, notice.canOpen), (own.id, true));
          await team.detail(notice.incidentId, twin);
        }
      });

      test(
        'a closed report and one of another workspace are refused',
        () async {
          final incident = await team.report();
          final stranger = Team(sessionBuilder, endpoints);
          await stranger.create();
          await expectLater(
            endpoints.incident.supportIncident(
              stranger.reporter.session,
              stranger.workspaceId,
              incident.id!,
            ),
            throwsRelay(RelayErrorCode.notFound),
          );
          await expectLater(
            nearby(stranger.reporter),
            throwsRelay(RelayErrorCode.notFound),
          );
          final other = await team.join();
          await meToo(other, incident);
          await endpoints.incident.cancelIncident(
            team.admin.session,
            ws,
            incident.id!,
          );
          expect(
            (await noticesOf(other)).single.type,
            NoticeType.reportCancelled,
          );
          expect(await nearby(other), isEmpty);
          await expectLater(
            meToo(await team.join(), incident),
            throwsRelay(RelayErrorCode.conflict),
          );
        },
      );
    });

    group('Stars:', () {
      Future<void> rate(Person person, Incident incident, int stars) =>
          endpoints.incident.rateIncident(
            person.session,
            ws,
            incident.id!,
            stars,
          );

      test(
        'only the reporter gives them, and only once it is checked',
        () async {
          final worker = await team.responder();
          final incident = await team.report();
          await expectLater(
            rate(team.reporter, incident, 5),
            throwsRelay(RelayErrorCode.conflict),
          );
          await fixed(worker, incident);
          expect((await team.detail(incident.id!)).canRate, isFalse);
          expect(
            (await team.detail(incident.id!, team.reporter)).canRate,
            isTrue,
          );
          for (final other in [team.admin, worker, await team.join()]) {
            await expectLater(
              rate(other, incident, 5),
              throwsRelay(RelayErrorCode.notFound),
            );
          }
          for (final stars in [0, 6]) {
            await expectLater(
              rate(team.reporter, incident, stars),
              throwsRelay(RelayErrorCode.invalidInput),
            );
          }
          await rate(team.reporter, incident, 2);
          await rate(team.reporter, incident, 4);
          expect((await team.detail(incident.id!)).incident.rating, 4);

          final summary = await endpoints.admin.analytics(
            team.admin.session,
            ws,
            7,
          );
          expect((summary.averageRating, summary.ratings), (4.0, 1));
        },
      );

      test('reopening the report takes them back', () async {
        final incident = await fixed(await team.responder());
        await rate(team.reporter, incident, 1);
        await endpoints.admin.reopenIncident(
          team.admin.session,
          ws,
          incident.id!,
          'Leaks again',
        );
        expect((await team.detail(incident.id!)).incident.rating, isNull);
      });
    });

    group('Repeats:', () {
      /// Reports saved earlier, so that new ones are not merged into them.
      Future<void> earlier(
        int days, {
        IncidentStatus status = IncidentStatus.verified,
      }) => Incident.db.insertRow(
        session,
        Incident(
          workspaceId: ws,
          reporterMemberId: team.reporter.id,
          title: 'Leak',
          description: 'Leak',
          rawText: 'Leak',
          categoryKey: 'plumbing',
          zoneName: 'Lobby',
          status: status,
          requiredSkills: [],
          photoUrls: [],
          createdAt: DateTime.now().subtract(Duration(days: days)),
        ),
      );
      Future<List<Notice>> alerts() async => [
        for (final n in await noticesOf(team.admin))
          if (n.type == NoticeType.repeatProblem) n,
      ];

      test('old, cancelled and merged reports do not count', () async {
        await earlier(40);
        await earlier(3, status: IncidentStatus.cancelled);
        await earlier(20);
        await team.report();
        expect(await alerts(), isEmpty);
        await earlier(10);
        await endpoints.incident.createIncident(
          (await team.join()).session,
          ws,
          'Water leaking from the ceiling again',
          'Lobby',
        );
        // Merged into the first, so it is not a new problem.
        expect(await alerts(), isEmpty);
        final summary = await endpoints.admin.analytics(
          team.admin.session,
          ws,
          7,
        );
        final repeat = summary.repeats.single;
        expect((repeat.zoneName, repeat.categoryKey), ('Lobby', 'plumbing'));
        expect(repeat.count, 3);
      });

      test('the third report of the month tells the admins where and how '
          'often', () async {
        await earlier(20);
        await earlier(10);
        await team.report();
        final alert = (await alerts()).single;
        expect(alert.detail, '3 reports in Lobby in 30 days');
        expect(alert.canOpen, isTrue);
      });
    });
  });
}
