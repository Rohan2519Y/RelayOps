import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/seed/demo_seed.dart';
import 'package:relayops_server/src/services/incident_sweeper.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show signedIn, throwsRelay;

void main() {
  withServerpod('Given the demo workspace', (sessionBuilder, endpoints) {
    late Session session;
    late Workspace demo;
    late TestSessionBuilder admin;

    setUp(() async {
      session = sessionBuilder.build();
      AuthServices.set(
        tokenManagerBuilders: [JwtConfigFromPasswords()],
        identityProviderBuilders: [
          ServerpodCloudEmailIdpConfig(appDisplayName: 'RelayOps'),
        ],
      );
      expect(await DemoSeed.create(session), isTrue);
      final account = await EmailAccount.db.findFirstRow(
        session,
        where: (t) => t.email.equals(DemoSeed.adminEmail),
      );
      demo = (await Workspace.db.findFirstRow(
        session,
        where: (t) => t.createdByUserId.equals(account!.authUserId),
      ))!;
      admin = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          account!.authUserId.toString(),
          {},
        ),
      );
    });

    Future<int> reports() => Incident.db.count(
      session,
      where: (t) => t.workspaceId.equals(demo.id!),
    );
    Future<bool> resetIn(Duration time) =>
        DemoSeed.resetIfQuiet(session, now: DateTime.now().add(time));
    Future<Incident> visit() => endpoints.incident.createIncident(
      admin,
      demo.id!,
      'Water leaking onto the stairs',
      'Lobby',
    );

    test('when nobody changed it then it stays until it is old', () async {
      expect(await resetIn(Duration.zero), isFalse);
      expect(await resetIn(const Duration(hours: 5)), isFalse);
      expect(await resetIn(const Duration(hours: 7)), isTrue);
    });

    test('when it is reset then everyone watching is told', () async {
      for (final email in [
        DemoSeed.adminEmail,
        DemoSeed.responderEmail,
        DemoSeed.reporterEmail,
      ]) {
        final account = await EmailAccount.db.findFirstRow(
          session,
          where: (t) => t.email.equals(email),
        );
        final person = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            account!.authUserId.toString(),
            {},
          ),
        );
        final seen = <String>[];
        final watching = endpoints.workspaceStream
            .watchWorkspace(person, demo.id!)
            .listen((event) => seen.add(event.eventType));
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await DemoSeed.reset(session, demo.id!);
        await Future<void>.delayed(const Duration(milliseconds: 300));
        await watching.cancel();
        expect(seen, ['connected', 'demo_reset'], reason: email);
      }
    });

    test('when a report is opened then its history is in order', () async {
      final incidents = await Incident.db.find(
        session,
        where: (t) => t.workspaceId.equals(demo.id!),
      );
      for (final incident in incidents) {
        final detail = await endpoints.incident.getIncident(
          admin,
          demo.id!,
          incident.id!,
        );
        final times = [for (final e in detail.timeline) e.createdAt];
        expect(detail.timeline.first.eventType, 'created');
        expect(times, [...times]..sort(), reason: incident.title);
      }
    });

    test('when it is opened then there is something late and unread', () async {
      final summary = await endpoints.admin.dashboardSummary(admin, demo.id!);
      expect(summary.overdue, greaterThan(0));
      final home = await endpoints.workspace.openWorkspace(admin, demo.id!);
      expect(home.unread, greaterThan(0));
      final notices = await endpoints.notice.listNotices(admin, demo.id!);
      expect(
        {for (final notice in notices) notice.type},
        containsAll({
          NoticeType.overdue,
          NoticeType.toVerify,
          NoticeType.needsAssignment,
        }),
      );
    });

    test('when the server marks a report late then it is not reset', () async {
      await Incident.db.updateWhere(
        session,
        where: (t) =>
            t.workspaceId.equals(demo.id!) &
            t.status.equals(IncidentStatus.accepted),
        columnValues: (t) => [
          t.dueAt(DateTime.now().subtract(const Duration(minutes: 1))),
        ],
      );
      await IncidentSweeper.sweep(session);
      final marked = await TimelineEvent.db.count(
        session,
        where: (t) =>
            t.workspaceId.equals(demo.id!) & t.eventType.equals('overdue'),
      );
      expect(marked, greaterThan(2));
      expect(await resetIn(const Duration(minutes: 31)), isFalse);
    });

    test('when a visitor has left then it is reset once', () async {
      final before = await reports();
      await visit();
      expect(await reports(), before + 1);

      expect(await resetIn(const Duration(minutes: 20)), isFalse);
      expect(await reports(), before + 1);
      expect(await resetIn(const Duration(minutes: 31)), isTrue);
      expect(await reports(), before);
      expect(await resetIn(const Duration(minutes: 31)), isFalse);
    });

    test('when people were renamed then they get their names back', () async {
      final joined = await endpoints.workspace.joinWorkspace(
        signedIn(sessionBuilder),
        demo.inviteCode,
      );
      await WorkspaceMember.db.updateWhere(
        session,
        where: (t) => t.id.equals(joined.memberId),
        columnValues: (t) => [t.displayName('Ravi Kumar')],
      );
      await endpoints.member.setMyName(admin, demo.id!, 'Someone Else');
      await visit();
      expect(await resetIn(const Duration(minutes: 31)), isTrue);

      final profile = await endpoints.member.myProfile(admin, demo.id!);
      expect(profile.displayName, 'Priya Nair');
      final visitor = await WorkspaceMember.db.findById(
        session,
        joined.memberId,
      );
      expect(visitor!.role, MemberRole.reporter);
    });

    test(
      'when the demo admin makes a workspace then it is not reset',
      () async {
        final own = await endpoints.workspace.createWorkspace(
          admin,
          'My own',
          'facility',
        );
        await expectLater(
          endpoints.admin.resetDemo(admin, own.workspaceId),
          throwsRelay(RelayErrorCode.forbidden),
        );
        await endpoints.admin.resetDemo(admin, demo.id!);
      },
    );
  });
}
