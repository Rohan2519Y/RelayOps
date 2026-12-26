import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/home/home_page.dart';
import '../features/incidents/incident_screen.dart';
import '../features/incidents/report_screen.dart';
import '../features/notices/notices_screen.dart';
import '../features/workspace/create_workspace_screen.dart';
import '../features/workspace/join_workspace_screen.dart';
import '../features/workspace/workspace_home_screen.dart';
import '../features/workspace/workspace_picker_screen.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const signUp = '/sign-in?new=1';
  static const welcome = '/welcome';
  static const workspaces = '/';
  static const create = '/create';
  static const join = '/join';
  static String workspace(int id) => '/w/$id';
  static String notifications(int id) => '/w/$id/notifications';
  static String report(int id) => '/w/$id/report';
  static String incident(int id, int incidentId) => '/w/$id/i/$incidentId';
}

/// Signed-out users only ever see the home page and the sign-in screen. The server enforces
/// access; this only decides what to draw.
GoRouter buildRouter() => GoRouter(
  refreshListenable: client.auth.authInfoListenable,
  redirect: (context, state) {
    final signingIn = state.matchedLocation == Routes.signIn;
    final welcome = state.matchedLocation == Routes.welcome;
    if (!client.auth.isAuthenticated) {
      return signingIn || welcome ? null : Routes.welcome;
    }
    return signingIn || welcome ? Routes.workspaces : null;
  },
  routes: [
    GoRoute(
      path: Routes.signIn,
      builder: (_, state) =>
          SignInScreen(newAccount: state.uri.queryParameters['new'] == '1'),
    ),
    GoRoute(
      path: Routes.welcome,
      builder: (_, _) => const HomePage(),
    ),
    GoRoute(
      path: Routes.workspaces,
      builder: (_, _) => const WorkspacePickerScreen(),
      routes: [
        GoRoute(
          path: 'create',
          builder: (_, _) => const CreateWorkspaceScreen(),
        ),
        GoRoute(path: 'join', builder: (_, _) => const JoinWorkspaceScreen()),
        GoRoute(
          path: 'w/:id',
          redirect: (_, state) =>
              int.tryParse(state.pathParameters['id'] ?? '') == null
              ? Routes.workspaces
              : null,
          builder: (_, state) => WorkspaceHomeScreen(
            workspaceId: int.parse(state.pathParameters['id']!),
          ),
          routes: [
            GoRoute(
              path: 'report',
              builder: (_, state) => ReportScreen(
                workspaceId: int.parse(state.pathParameters['id']!),
              ),
            ),
            GoRoute(
              path: 'notifications',
              builder: (_, state) => NoticesScreen(
                workspaceId: int.parse(state.pathParameters['id']!),
              ),
            ),
            // A tab now. Old links open the workspace.
            GoRoute(
              path: 'analytics',
              redirect: (_, state) => '/w/${state.pathParameters['id']}',
            ),
            GoRoute(
              path: 'i/:incidentId',
              redirect: (_, state) =>
                  int.tryParse(state.pathParameters['incidentId'] ?? '') == null
                  ? Routes.workspaces
                  : null,
              builder: (_, state) => IncidentScreen(
                workspaceId: int.parse(state.pathParameters['id']!),
                incidentId: int.parse(state.pathParameters['incidentId']!),
                // What the list already had, to show while loading.
                preview: state.extra is Incident
                    ? state.extra! as Incident
                    : null,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
