// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/first_run.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';

/// Three cards shown once, before the first sign-in.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _icons = [
    Icons.add_alert_outlined,
    Icons.person_pin_circle_outlined,
    Icons.verified_outlined,
  ];

  final _pages = PageController();
  var _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await finishFirstRun();
    if (mounted) context.go(Routes.signIn);
  }

  void _next() {
    if (_page == Strings.onboarding.length - 1) {
      _finish();
    } else {
      _pages.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _page == Strings.onboarding.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _finish,
                      child: const Text(Strings.skip),
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: _pages,
                      onPageChanged: (page) => setState(() => _page = page),
                      children: [
                        for (final (index, card) in Strings.onboarding.indexed)
                          Center(
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconBadge(_icons[index], size: 112),
                                  const SizedBox(height: AppSpacing.xxl),
                                  Text(
                                    card.title,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  Text(
                                    card.body,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      for (var i = 0; i < Strings.onboarding.length; i++)
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: i == _page
                              ? AppColors.accent
                              : AppColors.outline,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _next,
                    child: Text(last ? Strings.getStarted : Strings.next),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
