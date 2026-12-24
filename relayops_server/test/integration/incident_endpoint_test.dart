import 'dart:typed_data';

import 'package:relayops_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

var _userCount = 500;

/// A new user id per call, so that rate limits never leak between tests.
String newUserId() {
  _userCount++;
  return '00000000-0000-4000-9000-${_userCount.toString().padLeft(12, '0')}';
}

TestSessionBuilder signedIn(TestSessionBuilder builder) => builder.copyWith(
  authentication: AuthenticationOverride.authenticationInfo(newUserId(), {}),
);

Matcher throwsRelay(RelayErrorCode code) =>
    throwsA(isA<RelayException>().having((e) => e.code, 'code', code));

final jpeg = ByteData.sublistView(
  Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4]),
);

void main() {
  withServerpod('Given incidents in a workspace', (sessionBuilder, endpoints) {
    late TestSessionBuilder admin, reporter, other, responder, outsider;
    late int workspaceId, outsiderWorkspaceId;

    setUp(() async {
      admin = signedIn(sessionBuilder);
      reporter = signedIn(sessionBuilder);
      other = signedIn(sessionBuilder);
      responder = signedIn(sessionBuilder);
      outsider = signedIn(sessionBuilder);

      final created = await endpoints.workspace.createWorkspace(
        admin,
        'Depot',
        'facility',
      );
      workspaceId = created.workspaceId;
      for (final user in [reporter, other]) {
        await endpoints.workspace.joinWorkspace(user, created.inviteCode!);
      }
      final joined = await endpoints.workspace.joinWorkspace(
        responder,
        created.inviteCode!,
      );
      final session = sessionBuilder.build();
      final member = await WorkspaceMember.db.findById(
        session,
        joined.memberId,
      );
      await WorkspaceMember.db.updateRow(
        session,
        member!.copyWith(role: MemberRole.responder),
      );
      outsiderWorkspaceId = (await endpoints.workspace.createWorkspace(
        outsider,
        'Elsewhere',
        'facility',
      )).workspaceId;
    });

    Future<Incident> report([TestSessionBuilder? by]) =>
        endpoints.incident.createIncident(
          by ?? reporter,
          workspaceId,
          'Water leaking from the ceiling',
          'Lobby',
        );

    /// Puts a file where an upload would have put it.
    Future<String> upload(Incident incident, ByteData bytes) async {
      final permission = await endpoints.upload.getUploadDescription(
        reporter,
        workspaceId,
        incident.id!,
        bytes.lengthInBytes,
      );
      await sessionBuilder.build().storage.storeFile(
        storageId: 'private',
        path: permission.path,
        byteData: bytes,
      );
      return permission.path;
    }

    test('when reported then it is saved with a timeline entry', () async {
      final incident = await report();
      final detail = await endpoints.incident.getIncident(
        reporter,
        workspaceId,
        incident.id!,
      );

      expect(detail.incident.status, IncidentStatus.triaged);
      expect(detail.incident.zoneName, 'Lobby');
      expect(detail.incident.categoryKey, 'plumbing');
      expect(detail.incident.priority, Priority.high);
      expect(detail.incident.requiredSkills, ['plumbing']);
      expect(detail.incident.triageSource, TriageSource.rules);
      // Nobody is available, so it waits for an admin.
      expect(detail.incident.needsManualAssignment, isTrue);
      expect(detail.timeline.map((e) => e.eventType), [
        'created',
        'triaged',
        'escalated',
      ]);
      expect(detail.canCancel, isTrue);
      expect(detail.canAddPhoto, isTrue);
    });

    test('when the zone or text is wrong then nothing is saved', () async {
      for (final (text, zone) in [
        ('Leak', 'Stage'),
        ('  ', 'Lobby'),
        ('x' * 1001, 'Lobby'),
      ]) {
        await expectLater(
          endpoints.incident.createIncident(reporter, workspaceId, text, zone),
          throwsRelay(RelayErrorCode.invalidInput),
        );
      }
      expect(
        await endpoints.incident.listIncidents(admin, workspaceId),
        isEmpty,
      );
    });

    test('when an outsider calls anything then it is not found', () async {
      final incident = await report();
      final id = incident.id!;
      final calls = <Future<Object?> Function()>[
        () => endpoints.incident.listZones(outsider, workspaceId),
        () => report(outsider),
        () => endpoints.incident.listIncidents(outsider, workspaceId),
        () => endpoints.incident.getIncident(outsider, workspaceId, id),
        () => endpoints.incident.cancelIncident(outsider, workspaceId, id),
        () => endpoints.upload.getUploadDescription(
          outsider,
          workspaceId,
          id,
          8,
        ),
        () => endpoints.upload.verifyUpload(outsider, workspaceId, id, 'x'),
        () => endpoints.upload.getPhoto(outsider, workspaceId, id, 0),
        // A real id, asked for through the outsider's own workspace.
        () => endpoints.incident.getIncident(outsider, outsiderWorkspaceId, id),
        () => endpoints.incident.cancelIncident(
          outsider,
          outsiderWorkspaceId,
          id,
        ),
        () => endpoints.upload.getPhoto(outsider, outsiderWorkspaceId, id, 0),
      ];
      for (final call in calls) {
        await expectLater(call(), throwsRelay(RelayErrorCode.notFound));
      }
    });

    test('when listing then each role sees only what it may', () async {
      final mine = await report();
      await report(other);

      Future<List<Incident>> list(TestSessionBuilder user) =>
          endpoints.incident.listIncidents(user, workspaceId);

      expect(await list(admin), hasLength(2));
      expect((await list(reporter)).map((i) => i.id), [mine.id]);
      expect(await list(responder), isEmpty);
      for (final user in [other, responder]) {
        await expectLater(
          endpoints.incident.getIncident(user, workspaceId, mine.id!),
          throwsRelay(RelayErrorCode.notFound),
        );
      }
    });

    test('when a responder has a task then they see that incident', () async {
      final incident = await report();
      final session = sessionBuilder.build();
      final members = await WorkspaceMember.db.find(
        session,
        where: (t) =>
            t.workspaceId.equals(workspaceId) &
            t.role.equals(MemberRole.responder),
      );
      await Task.db.insertRow(
        session,
        Task(
          workspaceId: workspaceId,
          incidentId: incident.id!,
          assigneeMemberId: members.single.id!,
          assignmentScore: 1,
          acceptDeadline: DateTime.now(),
          proofPhotoUrls: [],
        ),
      );

      final seen = await endpoints.incident.listIncidents(
        responder,
        workspaceId,
      );
      expect(seen.single.id, incident.id);
      final detail = await endpoints.incident.getIncident(
        responder,
        workspaceId,
        incident.id!,
      );
      expect(detail.canCancel, isFalse);
      expect(detail.canAddPhoto, isFalse);
    });

    test('when paging then newest come first without repeats', () async {
      final ids = [for (var i = 0; i < 5; i++) (await report()).id!];

      final first = await endpoints.incident.listIncidents(
        admin,
        workspaceId,
        limit: 3,
      );
      final rest = await endpoints.incident.listIncidents(
        admin,
        workspaceId,
        limit: 3,
        beforeId: first.last.id,
      );

      expect([...first, ...rest].map((i) => i.id), ids.reversed);
    });

    test('when cancelling then only the allowed people can', () async {
      final incident = await report();
      final id = incident.id!;
      await expectLater(
        endpoints.incident.cancelIncident(other, workspaceId, id),
        throwsRelay(RelayErrorCode.notFound),
      );

      await endpoints.incident.cancelIncident(reporter, workspaceId, id);

      final detail = await endpoints.incident.getIncident(
        admin,
        workspaceId,
        id,
      );
      expect(detail.incident.status, IncidentStatus.cancelled);
      expect(detail.timeline.map((e) => e.eventType), [
        'created',
        'triaged',
        'escalated',
        'cancelled',
      ]);
      await expectLater(
        endpoints.incident.cancelIncident(admin, workspaceId, id),
        throwsRelay(RelayErrorCode.forbidden),
      );
    });

    test('when reporting too fast then the eleventh is refused', () async {
      for (var i = 0; i < 10; i++) {
        await report();
      }
      await expectLater(report(), throwsRelay(RelayErrorCode.rateLimited));
    });

    test('when a photo is uploaded then only allowed people get it', () async {
      final incident = await report();
      final path = await upload(incident, jpeg);

      for (var i = 0; i < 2; i++) {
        await endpoints.upload.verifyUpload(
          reporter,
          workspaceId,
          incident.id!,
          path,
        );
      }

      final detail = await endpoints.incident.getIncident(
        admin,
        workspaceId,
        incident.id!,
      );
      expect(detail.incident.photoUrls, [path]);
      final bytes = await endpoints.upload.getPhoto(
        admin,
        workspaceId,
        incident.id!,
        0,
      );
      expect(bytes.lengthInBytes, jpeg.lengthInBytes);
      final link = await endpoints.upload.getPhotoLink(
        admin,
        workspaceId,
        incident.id!,
        0,
        proof: false,
      );
      expect(Uri.parse(link!).hasScheme, isTrue);
      for (final user in [other, responder]) {
        await expectLater(
          endpoints.upload.getPhoto(user, workspaceId, incident.id!, 0),
          throwsRelay(RelayErrorCode.notFound),
        );
        await expectLater(
          endpoints.upload.getPhotoLink(
            user,
            workspaceId,
            incident.id!,
            0,
            proof: false,
          ),
          throwsRelay(RelayErrorCode.notFound),
        );
      }
    });

    test('when the file is not an image then it is refused', () async {
      final incident = await report();
      final path = await upload(
        incident,
        ByteData.sublistView(Uint8List.fromList('<html></html>'.codeUnits)),
      );

      await expectLater(
        endpoints.upload.verifyUpload(
          reporter,
          workspaceId,
          incident.id!,
          path,
        ),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });

    test('when the path belongs to another incident then refused', () async {
      final first = await report();
      final second = await report();
      final path = await upload(first, jpeg);

      await expectLater(
        endpoints.upload.verifyUpload(reporter, workspaceId, second.id!, path),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });

    test('when three photos are attached then no more are allowed', () async {
      final incident = await report();
      for (var i = 0; i < 3; i++) {
        await endpoints.upload.verifyUpload(
          reporter,
          workspaceId,
          incident.id!,
          await upload(incident, jpeg),
        );
      }

      await expectLater(
        upload(incident, jpeg),
        throwsRelay(RelayErrorCode.forbidden),
      );
    });

    test('when a photo is too large then no upload is allowed', () async {
      final incident = await report();

      await expectLater(
        endpoints.upload.getUploadDescription(
          reporter,
          workspaceId,
          incident.id!,
          5 * 1024 * 1024 + 1,
        ),
        throwsRelay(RelayErrorCode.invalidInput),
      );
    });
  });
}
