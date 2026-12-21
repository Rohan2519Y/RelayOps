// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/demo.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/action_button.dart';
import '../../widgets/states.dart';

/// Email sign-up and sign-in. The router moves on once a session exists.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late final _controller = _CheckedEmailController(
    onAlreadyRegistered: () {
      if (mounted) showMessage(context, Strings.alreadyRegistered);
    },
    onError: _showError,
  );

  void _showError(Object error) => showMessage(
    context,
    error is UserFacingException &&
            error.originalException is ServerpodClientNetworkException
        ? Strings.serverUnreachable
        : Strings.signInFailed,
  );

  Future<void> _demo(String email) async {
    try {
      final auth = await client.emailIdp.login(
        email: email,
        password: Demo.password,
      );
      await client.auth.updateSignedInUser(auth);
    } catch (error) {
      if (!mounted) return;
      showMessage(
        context,
        error is ServerpodClientException
            ? Strings.serverUnreachable
            : Strings.demoFailed,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: FormPage(
        alignment: Alignment.center,
        children: [
          const Center(child: _LogoMark()),
          const SizedBox(height: AppSpacing.lg),
          Text(
            Strings.appName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            Strings.tagline,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Center(child: _About()),
          const SizedBox(height: 32),
          Center(
            child: SignInWidget(
              client: client,
              onError: _showError,
              emailSignInWidget: EmailSignInWidget(controller: _controller),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 384),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.card,
                  border: Border.all(color: AppColors.outline),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        Strings.demoTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        Strings.demoHint,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: AppSpacing.sm,
                        children: [
                          ActionButton(
                            style: ActionStyle.outlined,
                            icon: Icons.admin_panel_settings_outlined,
                            label: Strings.demoAdmin,
                            onPressed: () => _demo(Demo.adminEmail),
                          ),
                          ActionButton(
                            style: ActionStyle.outlined,
                            icon: Icons.engineering_outlined,
                            label: Strings.demoResponder,
                            onPressed: () => _demo(Demo.responderEmail),
                          ),
                          ActionButton(
                            style: ActionStyle.outlined,
                            icon: Icons.campaign_outlined,
                            label: Strings.demoReporter,
                            onPressed: () => _demo(Demo.reporterEmail),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What the app is for, in a sentence and three steps.
class _About extends StatelessWidget {
  const _About();

  static const _icons = [
    Icons.add_a_photo_outlined,
    Icons.person_pin_circle_outlined,
    Icons.verified_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 384),
      child: Column(
        children: [
          Text(
            Strings.about,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (index, (title, text)) in Strings.aboutSteps.indexed)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        DecoratedBox(
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceHigh,
                            shape: BoxShape.circle,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Icon(
                              _icons[index],
                              size: 22,
                              color: AppColors.accentLight,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '${index + 1}. $title',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.accentLight, AppColors.accent],
      ),
      borderRadius: BorderRadius.all(Radius.circular(24)),
    ),
    child: SizedBox.square(
      dimension: 80,
      child: Icon(Icons.hub_outlined, size: 44, color: Colors.white),
    ),
  );
}

/// Checks the email before sending a sign-up code. Serverpod sends no code to
/// an email that already has an account, so without this check the user would
/// wait for a code that never arrives.
class _CheckedEmailController extends EmailAuthController {
  _CheckedEmailController({
    required this.onAlreadyRegistered,
    required super.onError,
  }) : super(client: client, startScreen: EmailFlowScreen.startRegistration);

  final VoidCallback onAlreadyRegistered;

  @override
  Future<void> startRegistration() async {
    try {
      final email = emailController.text.trim();
      emailValidation.call(email);
      if (await client.authCheck.isEmailRegistered(email)) {
        navigateTo(EmailFlowScreen.login);
        onAlreadyRegistered();
        return;
      }
    } on Object {
      // The normal flow below reports invalid emails and network errors.
    }
    return super.startRegistration();
  }
}
