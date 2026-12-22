// ignore_for_file: avoid_print
// Puts the cloud demo workspace back to its scripted state.
import 'package:relayops_client/relayops_client.dart';

class _Bearer implements ClientAuthKeyProvider {
  _Bearer(this.token);
  final String token;
  @override
  Future<String?> get authHeaderValue async =>
      wrapAsBearerAuthHeaderValue(token);
}

Future<void> main(List<String> args) async {
  final url = args.isEmpty
      ? 'https://relayops.api.serverpod.space/'
      : args.first;
  final anonymous = Client(url, connectionTimeout: const Duration(seconds: 60));
  final auth = await anonymous.emailIdp.login(
    email: 'demo-admin@example.com',
    password: 'Demo-RelayOps-2026!',
  );
  final admin = Client(url, connectionTimeout: const Duration(seconds: 60))
    ..authKeyProvider = _Bearer(auth.token);
  final ws = (await admin.workspace.listMyWorkspaces())
      .firstWhere((w) => w.name == 'Greenfield Campus')
      .workspaceId;
  await admin.admin.resetDemo(ws);
  print('Demo reset.');
}
