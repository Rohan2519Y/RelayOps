import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/strings.dart';
import '../../core/theme.dart';
import 'live_provider.dart';

/// "You are offline" once the live connection has been down for a few
/// seconds. Short drops and the first connect show nothing.
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner(this.workspaceId, {super.key});

  final int workspaceId;

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  static const _grace = Duration(seconds: 4);

  Timer? _timer;
  var _show = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _track(bool live) {
    _timer?.cancel();
    if (live) {
      if (_show) setState(() => _show = false);
    } else {
      _timer = Timer(_grace, () {
        if (mounted) setState(() => _show = true);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // The state starts as "not connected", so the grace time covers start-up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _track(ref.read(liveProvider(widget.workspaceId)));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(liveProvider(widget.workspaceId), (_, live) => _track(live));
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: _show
          ? Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                color: AppColors.medium.withValues(alpha: 0.18),
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm,
                  horizontal: AppSpacing.lg,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    const Icon(
                      Icons.cloud_off,
                      size: 16,
                      color: AppColors.medium,
                    ),
                    Flexible(
                      child: Text(
                        Strings.offlineBanner,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const SizedBox(width: double.infinity),
    );
  }
}
