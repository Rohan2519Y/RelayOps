import 'dart:async';

import 'package:relayops_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';
import 'workflow_test.dart' show Team;

void main() {
  withServerpod(
    'Given a responder whose availability is just being saved',
    (sessionBuilder, endpoints) {
      test('when an admin changes their role then both changes stay', () async {
        final team = Team(sessionBuilder, endpoints);
        await team.create();
        final session = sessionBuilder.build();
        addTearDown(
          () => Workspace.db.deleteWhere(
            session,
            where: (t) => t.id.equals(team.workspaceId),
          ),
        );
        final worker = await team.responder();

        final saved = Completer<void>();
        final commit = Completer<void>();
        final availability = session.db.transaction((tx) async {
          final row = await WorkspaceMember.db.findById(
            session,
            worker.id,
            lockMode: LockMode.forUpdate,
            transaction: tx,
          );
          await WorkspaceMember.db.updateRow(
            session,
            row!.copyWith(availability: Availability.busy),
            transaction: tx,
          );
          saved.complete();
          await commit.future;
        });
        await saved.future;
        final role = endpoints.member.updateMemberRole(
          team.admin.session,
          team.workspaceId,
          worker.id,
          MemberRole.admin,
        );
        // Long enough for the role change to reach the row and wait for it.
        await Future<void>.delayed(const Duration(milliseconds: 500));
        commit.complete();
        await availability;
        await role;

        final after = await WorkspaceMember.db.findById(session, worker.id);
        expect(after!.role, MemberRole.admin);
        expect(after.availability, Availability.busy);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
