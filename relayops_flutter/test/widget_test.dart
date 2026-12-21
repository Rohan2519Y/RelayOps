// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relayops/core/strings.dart';
import 'package:relayops/features/workspace/workspace_picker_screen.dart';
import 'package:relayops/features/workspace/workspace_providers.dart';
import 'package:relayops_client/relayops_client.dart';

Future<void> pumpPicker(
  WidgetTester tester,
  List<WorkspaceSummary> workspaces,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [myWorkspacesProvider.overrideWith((ref) => workspaces)],
      child: const MaterialApp(home: WorkspacePickerScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('without workspaces offers create and join', (tester) async {
    await pumpPicker(tester, []);

    expect(find.text(Strings.noWorkspaces), findsOneWidget);
    expect(find.text(Strings.createWorkspace), findsOneWidget);
    expect(find.text(Strings.joinWorkspace), findsOneWidget);
  });

  testWidgets('lists each workspace with the role in it', (tester) async {
    await pumpPicker(tester, [
      WorkspaceSummary(
        workspaceId: 1,
        name: 'Depot',
        templateKey: 'facility',
        memberId: 1,
        role: MemberRole.responder,
      ),
    ]);

    expect(find.text('Depot'), findsOneWidget);
    expect(find.text('Facility Team'), findsOneWidget);
    expect(find.text('Responder'), findsOneWidget);
    expect(find.text(Strings.noWorkspaces), findsNothing);
  });
}
