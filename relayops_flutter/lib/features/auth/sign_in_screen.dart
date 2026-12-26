// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../../client.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/logo.dart';
import '../../widgets/states.dart';
import 'demo_buttons.dart';

/// Email sign-up and sign-in. The router moves on once a session exists.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.newAccount = false});

  /// Starts with creating an account instead of signing in.
  final bool newAccount;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late final _controller = _CheckedEmailController(
    startScreen: widget.newAccount
        ? EmailFlowScreen.startRegistration
        : EmailFlowScreen.login,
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.welcome)),
      ),
      body: FormPage(
        children: [
          const Center(child: LogoMark()),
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
          const SizedBox(height: AppSpacing.xxl),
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
              child: const DemoButtons(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Checks the email before sending a sign-up code. Serverpod sends no code to
/// an email that already has an account, so without this check the user would
/// wait for a code that never arrives.
class _CheckedEmailController extends EmailAuthController {
  _CheckedEmailController({
    required this.onAlreadyRegistered,
    required super.onError,
    required super.startScreen,
  }) : super(client: client);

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
