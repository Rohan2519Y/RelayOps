import 'package:go_router/go_router.dart';
import 'package:relayops_client/relayops_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/analytics/analytics_screen.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/incidents/incident_screen.dart';
import '../features/incidents/report_screen.dart';
import '../features/workspace/create_workspace_screen.dart';
import '../features/workspace/join_workspace_screen.dart';
import '../features/workspace/workspace_home_screen.dart';
import '../features/workspace/workspace_picker_screen.dart';
import 'first_run.dart';

abstract final class Routes {
  static const signIn = '/sign-in';
  static const welcome = '/welcome';
  static const workspaces = '/';
  static const create = '/create';
  static const join = '/join';
  static String workspace(int id) => '/w/$id';
  static String report(int id) => '/w/$id/report';
  static String analytics(int id) => '/w/$id/analytics';
  static String incident(int id, int incidentId) => '/w/$id/i/$incidentId';
}

/// Signed-out users only ever see the sign-in screen. The server enforces
/// access; this only decides what to draw.
GoRouter buildRouter() => GoRouter(
  refreshListenable: client.auth.authInfoListenable,
  redirect: (context, state) {
    final signingIn = state.matchedLocation == Routes.signIn;
    final welcome = state.matchedLocation == Routes.welcome;
    if (!client.auth.isAuthenticated) {
      if (firstRun) return welcome ? null : Routes.welcome;
      return signingIn ? null : Routes.signIn;
    }
    return signingIn || welcome ? Routes.workspaces : null;
  },
  routes: [
    GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
    GoRoute(
      path: Routes.welcome,
      builder: (_, _) => const OnboardingScreen(),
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
              path: 'analytics',
              builder: (_, state) => AnalyticsScreen(
                workspaceId: int.parse(state.pathParameters['id']!),
              ),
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
