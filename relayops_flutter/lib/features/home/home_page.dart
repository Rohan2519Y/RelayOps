// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/cards.dart';
import '../../widgets/logo.dart';
import '../auth/demo_buttons.dart';
import 'journey.dart';

/// What a visitor sees before signing in: what the app does, and a way to try
/// it at once. Text and the app's own widgets only, so it adds nothing to
/// download.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _gap = SizedBox(height: 72);

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          final side = constraints.maxWidth > 1144
              ? (constraints.maxWidth - 1096) / 2
              : AppSpacing.xl;
          return ListView(
            padding: EdgeInsets.fromLTRB(side, AppSpacing.lg, side, 48),
            children: [
              const _TopBar(),
              SizedBox(height: wide ? 72 : 40),
              _Hero(wide: wide),
              _gap,
              const _Section(Strings.homeRolesTitle),
              const _Grid(minWidth: 280, children: _roles),
              _gap,
              const _Section(Strings.homeFeaturesTitle),
              const _Grid(minWidth: 300, children: _features),
              _gap,
              const _Section(Strings.homeSpeedTitle),
              const _Grid(minWidth: 220, children: _numbers),
              _gap,
              const _Start(),
              const SizedBox(height: 48),
              Text(
                Strings.builtWith,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  static const _roles = [
    _Point(Icons.campaign_outlined, Strings.homeReporter),
    _Point(Icons.engineering_outlined, Strings.homeResponder),
    _Point(Icons.admin_panel_settings_outlined, Strings.homeAdmin),
  ];

  static const _features = [
    _Point(Icons.person_pin_circle_outlined, Strings.homeAssign),
    _Point(Icons.timer_outlined, Strings.homeEscalate),
    _Point(Icons.alarm, Strings.homeTargets),
    _Point(Icons.merge_type, Strings.homeDuplicates),
    _Point(Icons.bolt_outlined, Strings.homeLive),
    _Point(Icons.lock_outline, Strings.homePrivate),
  ];

  static const _numbers = [
    _Number(Strings.speedOpen),
    _Number(Strings.speedLoad),
    _Number(Strings.speedQuery),
  ];
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const LogoMark(size: 36),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Text(
          Strings.appName,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      TextButton(
        onPressed: () => context.go(Routes.signIn),
        child: const Text(Strings.signIn),
      ),
    ],
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            Strings.homeTitle,
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: wide ? 52 : 36,
              height: 1.1,
              letterSpacing: -1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          Strings.about,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: AppColors.textMuted,
            height: 1.5,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        const DemoButtons(),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: () => context.go(Routes.signUp),
          child: const Text(Strings.createAccount),
        ),
      ],
    );
    if (!wide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xxl,
        children: [words, const Journey()],
      );
    }
    return Row(
      spacing: 64,
      children: [
        Expanded(flex: 6, child: words),
        const Expanded(flex: 5, child: Journey()),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
    ),
  );
}

/// As many equal columns as fit, up to three.
class _Grid extends StatelessWidget {
  const _Grid({required this.minWidth, required this.children});

  final double minWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppSpacing.xxl;
      final columns = ((constraints.maxWidth + gap) ~/ (minWidth + gap)).clamp(
        1,
        3,
      );
      final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: AppSpacing.xl,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.words);

  final IconData icon;
  final (String, String) words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (title, text) = words;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        IconBadge(icon),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              Text(
                text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Number extends StatelessWidget {
  const _Number(this.words);

  final (String, String) words;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (number, text) = words;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            number,
            style: theme.textTheme.displaySmall?.copyWith(
              color: AppColors.accentLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// The way in again, for those who read to the end.
class _Start extends StatelessWidget {
  const _Start();

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: const DemoButtons(),
    ),
  );
}
