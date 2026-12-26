// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/demo.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/action_button.dart';
import '../../widgets/cards.dart';
import '../../widgets/states.dart';

/// Opens the shared demo as one of three people, without signing up. The
/// router moves on once the session exists.
class DemoButtons extends StatelessWidget {
  const DemoButtons({super.key});

  static Future<void> _open(BuildContext context, String email) async {
    try {
      final auth = await client.emailIdp.login(
        email: email,
        password: Demo.password,
      );
      await client.auth.updateSignedInUser(auth);
    } catch (error) {
      if (!context.mounted) return;
      showMessage(
        context,
        error is ServerpodClientException
            ? Strings.serverUnreachable
            : Strings.demoFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget button(
      String label,
      IconData icon,
      String email, [
      ActionStyle style = ActionStyle.outlined,
    ]) => ActionButton(
      style: style,
      icon: icon,
      label: label,
      onPressed: () => _open(context, email),
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(Strings.demoTitle, style: theme.textTheme.titleMedium),
          Text(
            Strings.demoHint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          button(
            Strings.demoAdmin,
            Icons.admin_panel_settings_outlined,
            Demo.adminEmail,
            ActionStyle.filled,
          ),
          button(
            Strings.demoResponder,
            Icons.engineering_outlined,
            Demo.responderEmail,
          ),
          button(
            Strings.demoReporter,
            Icons.campaign_outlined,
            Demo.reporterEmail,
          ),
        ],
      ),
    );
  }
}
