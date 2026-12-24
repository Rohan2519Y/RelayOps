import 'package:serverpod/serverpod.dart' show Constant;
import 'package:relayops_server/src/generated/protocol.dart';
import 'package:relayops_server/src/seed/templates.dart';
import 'package:relayops_server/src/services/incident_sweeper.dart';
import 'package:relayops_server/src/services/triage_rules.dart';
import 'package:relayops_server/src/services/triage_service.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

List<Category> categoriesOf(String template) => [
  for (final MapEntry(key: key, value: (priority, skills))
      in workspaceTemplates[template]!.categories.entries)
    Category(
      workspaceId: 1,
      key: key,
      label: key,
      defaultPriority: priority,
      defaultSkills: skills,
    ),
];

void main() {
  group('Triage rules', () {
    for (final (template, text, category, priority) in [
      ('facility', 'Water leaking from a pipe', 'plumbing', Priority.high),
      ('facility', 'The AIR CONDITIONER is off', 'hvac', Priority.medium),
      ('facility', 'Garbage and a bad smell', 'cleaning', Priority.low),
      ('facility', 'Something odd here', 'general', Priority.low),
      // Life-safety words raise the priority.
      ('facility', 'Smoke from a socket', 'electrical', Priority.critical),
      ('facility', 'I can smell a gas leak', 'plumbing', Priority.critical),
      // Whole words only: "backpack" is not "ac", "firewall" is not "fire".
      ('facility', 'My backpack and firewall', 'general', Priority.low),
      // One match each: the higher default priority wins.
      ('facility', 'Water near a chair', 'plumbing', Priority.high),
      ('event', 'Someone fainted by the stage', 'medical', Priority.critical),
      ('event', 'The mic has no sound', 'tech_support', Priority.medium),
      ('event', 'We ran out of cups', 'resource_shortage', Priority.medium),
    ]) {
      test('"$text" is $category, ${priority.name}', () {
        final result = triageText(text, categoriesOf(template));

        expect(result.categoryKey, category);
        expect(result.priority, priority);
      });
    }

    test('the summary is one line of at most 120 characters', () {
      final result = triageText('a\nb ${'x' * 200}', categoriesOf('facility'));

      expect(result.summary, startsWith('a b x'));
      expect(result.summary, hasLength(120));
    });
  });

  withServerpod('Given a report whose triage did not run', (
    sessionBuilder,
    endpoints,
  ) {
    late int incidentId;

    setUp(() async {
      final admin = sessionBuilder.copyWith(
        authentication: AuthenticationOverride.authenticationInfo(
          '00000000-0000-4000-a000-000000000001',
          {},
        ),
      );
      final workspace = await endpoints.workspace.createWorkspace(
        admin,
        'Depot',
        'facility',
      );
      final incident = await Incident.db.insertRow(
        sessionBuilder.build(),
        Incident(
          workspaceId: workspace.workspaceId,
          reporterMemberId: workspace.memberId,
          title: 'Leak',
          description: 'Water leak',
          rawText: 'Water leak',
          requiredSkills: [],
          photoUrls: [],
          createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 5)),
        ),
      );
      incidentId = incident.id!;
    });

    Future<Incident> stored() async =>
        (await Incident.db.findById(sessionBuilder.build(), incidentId))!;

    test('when swept then it is triaged once', () async {
      final session = sessionBuilder.build();

      await IncidentSweeper.sweep(session);
      await IncidentSweeper.sweep(session);

      expect((await stored()).status, IncidentStatus.triaged);
      // Triaged, then flagged because nobody is available.
      expect(await TimelineEvent.db.count(session), 2);
    });

    test('when it keeps failing then it is flagged after 3 tries', () async {
      final session = sessionBuilder.build();
      var calls = 0;
      Future<void> sweep() => IncidentSweeper.sweep(
        session,
        triage: (_, _) async {
          calls++;
          throw StateError('down');
        },
      );

      for (var i = 0; i < 5; i++) {
        await sweep();
      }

      expect(calls, 3);
      expect((await stored()).needsManualAssignment, isTrue);
      expect((await stored()).status, IncidentStatus.reported);
    });
  });

  withServerpod(
    'Given several server instances sweeping',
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

      test('when they sweep at once then only one works', () async {
        final admin = sessionBuilder.copyWith(
          authentication: AuthenticationOverride.authenticationInfo(
            '00000000-0000-4000-a000-000000000002',
            {},
          ),
        );
        final workspace = await endpoints.workspace.createWorkspace(
          admin,
          'Depot',
          'facility',
        );
        final long = DateTime.now().subtract(const Duration(minutes: 5));
        final incident = await Incident.db.insertRow(
          sessionBuilder.build(),
          Incident(
            workspaceId: workspace.workspaceId,
            reporterMemberId: workspace.memberId,
            title: 'Leak',
            description: 'Water leak',
            rawText: 'Water leak',
            requiredSkills: [],
            photoUrls: [],
            createdAt: long,
            updatedAt: long,
          ),
        );
        final session = sessionBuilder.build();
        var triaged = 0;
        Future<bool> sweep() => IncidentSweeper.sweep(
          session,
          triage: (s, id) async {
            if (id == incident.id) triaged++;
            // Slow enough that the other sweeps start while this one runs.
            await Future<void>.delayed(const Duration(milliseconds: 300));
            return TriageService.apply(s, id);
          },
        );

        final ran = await Future.wait([sweep(), sweep(), sweep()]);

        expect(ran.where((r) => r), hasLength(1));
        expect(triaged, 1);
        final stored = await Incident.db.findById(session, incident.id!);
        expect(stored!.status, IncidentStatus.triaged);
        // The lock was released: the next sweep runs.
        expect(await IncidentSweeper.sweep(session), isTrue);
      });
    },
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
