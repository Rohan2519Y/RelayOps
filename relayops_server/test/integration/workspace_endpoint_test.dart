import 'package:relayops_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

var _userCount = 0;

/// A new user id per call, so that rate limits never leak between tests.
String newUserId() {
  _userCount++;
  return '00000000-0000-4000-8000-${_userCount.toString().padLeft(12, '0')}';
}

TestSessionBuilder signedIn(TestSessionBuilder builder) => builder.copyWith(
  authentication: AuthenticationOverride.authenticationInfo(newUserId(), {}),
);

Matcher throwsRelay(RelayErrorCode code) =>
    throwsA(isA<RelayException>().having((e) => e.code, 'code', code));

void main() {
  withServerpod('Given the workspace endpoint', (sessionBuilder, endpoints) {
    test('when not signed in then every method is rejected', () async {
      final calls = <Future<Object?> Function()>[
        () => endpoints.workspace.createWorkspace(
          sessionBuilder,
          'Depot',
          'facility',
        ),
        () => endpoints.workspace.joinWorkspace(sessionBuilder, 'ABCDEFGH'),
        () => endpoints.workspace.listMyWorkspaces(sessionBuilder),
        () => endpoints.workspace.getWorkspace(sessionBuilder, 1),
        () => endpoints.workspace.regenerateInviteCode(sessionBuilder, 1),
      ];
      for (final call in calls) {
        await expectLater(
          call(),
          throwsA(isA<ServerpodUnauthenticatedException>()),
        );
      }
    });

    for (final (template, categories, skills, zone) in [
      ('facility', 8, 7, 'Rooftop'),
      ('event', 7, 6, 'Backstage'),
    ]) {
      test('when creating from $template then it is seeded', () async {
        final admin = signedIn(sessionBuilder);
        final created = await endpoints.workspace.createWorkspace(
          admin,
          '  Depot  ',
          template,
        );

        expect(created.name, 'Depot');
        expect(created.role, MemberRole.admin);
        expect(created.inviteCode, matches(RegExp(r'^[A-Z0-9]{8}$')));

        final session = sessionBuilder.build();
        final id = created.workspaceId;
        expect(
          await Category.db.count(
            session,
            where: (t) => t.workspaceId.equals(id),
          ),
          categories,
        );
        expect(
          await SkillDef.db.count(
            session,
            where: (t) => t.workspaceId.equals(id),
          ),
          skills,
        );
        final zones = await Zone.db.find(
          session,
          where: (t) => t.workspaceId.equals(id),
        );
        expect(zones, hasLength(6));
        expect(zones.map((z) => z.name), contains(zone));
      });
    }

    test('when the input is invalid then nothing is created', () async {
      final user = signedIn(sessionBuilder);
      await expectLater(
        endpoints.workspace.createWorkspace(user, 'Depot', 'hospital'),
        throwsRelay(RelayErrorCode.invalidInput),
      );
      await expectLater(
        endpoints.workspace.createWorkspace(user, ' a ', 'facility'),
        throwsRelay(RelayErrorCode.invalidInput),
      );
      expect(await endpoints.workspace.listMyWorkspaces(user), isEmpty);
    });

    test('when joining then the user is a reporter without the code', () async {
      final admin = signedIn(sessionBuilder);
      final reporter = signedIn(sessionBuilder);
      final created = await endpoints.workspace.createWorkspace(
        admin,
        'Depot',
        'facility',
      );
      final code = created.inviteCode!;

      final joined = await endpoints.workspace.joinWorkspace(
        reporter,
        ' ${code.toLowerCase()} ',
      );
      expect(joined.role, MemberRole.reporter);
      expect(joined.inviteCode, isNull);
      final fetched = await endpoints.workspace.getWorkspace(
        reporter,
        created.workspaceId,
      );
      expect(fetched.inviteCode, isNull);
      final listed = await endpoints.workspace.listMyWorkspaces(reporter);
      expect(listed.single.inviteCode, isNull);

      // Joining again must not demote an existing admin.
      final again = await endpoints.workspace.joinWorkspace(admin, code);
      expect(again.role, MemberRole.admin);
      expect(again.memberId, created.memberId);
    });

    test('when in another workspace then B is invisible to A', () async {
      final adminA = signedIn(sessionBuilder);
      final adminB = signedIn(sessionBuilder);
      final a = await endpoints.workspace.createWorkspace(
        adminA,
        'Alpha',
        'facility',
      );
      final b = await endpoints.workspace.createWorkspace(
        adminB,
        'Bravo',
        'event',
      );

      await expectLater(
        endpoints.workspace.getWorkspace(adminA, b.workspaceId),
        throwsRelay(RelayErrorCode.notFound),
      );
      await expectLater(
        endpoints.workspace.regenerateInviteCode(adminA, b.workspaceId),
        throwsRelay(RelayErrorCode.notFound),
      );
      final listed = await endpoints.workspace.listMyWorkspaces(adminA);
      expect(listed.map((w) => w.workspaceId), [a.workspaceId]);
    });

    test('when a reporter regenerates the code then it is refused', () async {
      final admin = signedIn(sessionBuilder);
      final reporter = signedIn(sessionBuilder);
      final created = await endpoints.workspace.createWorkspace(
        admin,
        'Depot',
        'facility',
      );
      await endpoints.workspace.joinWorkspace(reporter, created.inviteCode!);

      await expectLater(
        endpoints.workspace.regenerateInviteCode(reporter, created.workspaceId),
        throwsRelay(RelayErrorCode.forbidden),
      );
    });

    test('when the code is regenerated then the old one stops', () async {
      final admin = signedIn(sessionBuilder);
      final created = await endpoints.workspace.createWorkspace(
        admin,
        'Depot',
        'facility',
      );
      final updated = await endpoints.workspace.regenerateInviteCode(
        admin,
        created.workspaceId,
      );

      expect(updated.inviteCode, isNot(created.inviteCode));
      await expectLater(
        endpoints.workspace.joinWorkspace(
          signedIn(sessionBuilder),
          created.inviteCode!,
        ),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });

    test('when guessing codes then the sixth attempt is blocked', () async {
      final guesser = signedIn(sessionBuilder);
      for (var i = 0; i < 5; i++) {
        await expectLater(
          endpoints.workspace.joinWorkspace(guesser, 'ZZZZZZZ$i'),
          throwsRelay(RelayErrorCode.invalidInput),
        );
      }
      await expectLater(
        endpoints.workspace.joinWorkspace(guesser, 'ZZZZZZZZ'),
        throwsRelay(RelayErrorCode.rateLimited),
      );
    });
  });

  withServerpod(
    'Given simultaneous requests',
    (sessionBuilder, endpoints) {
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

      test('when one user joins twice then there is one membership', () async {
        final admin = signedIn(sessionBuilder);
        final reporter = signedIn(sessionBuilder);
        final created = await endpoints.workspace.createWorkspace(
          admin,
          'Depot',
          'facility',
        );

        final results = await Future.wait([
          for (var i = 0; i < 4; i++)
            endpoints.workspace.joinWorkspace(reporter, created.inviteCode!),
        ]);

        expect(results.map((r) => r.memberId).toSet(), hasLength(1));
        final count = await WorkspaceMember.db.count(
          sessionBuilder.build(),
          where: (t) => t.workspaceId.equals(created.workspaceId),
        );
        expect(count, 2);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
