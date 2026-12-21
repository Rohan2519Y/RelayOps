// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/motion.dart';
import '../../widgets/action_button.dart';
import '../../core/router.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../widgets/states.dart';
import 'incident_card.dart';
import 'incident_providers.dart';

/// The slivers of a paged incident list. Rows are built as they scroll in.
List<Widget> incidentSlivers(
  BuildContext context,
  WidgetRef ref,
  IncidentQuery query, {
  required String emptyTitle,
  String? emptyMessage,
}) {
  final provider = incidentListProvider(query);
  return ref
      .watch(provider)
      .when(
        skipError: true,
        loading: () => const [
          SliverToBoxAdapter(
            child: SizedBox(height: 280, child: SkeletonList()),
          ),
        ],
        error: (error, _) => [
          SliverToBoxAdapter(
            child: ErrorRetry(
              error: error,
              onRetry: () => ref.invalidate(provider),
            ),
          ),
        ],
        data: (page) => [
          if (page.items.isEmpty)
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.assignment_outlined,
                title: emptyTitle,
                message: emptyMessage,
              ),
            )
          else
            SliverFadeIn(
              sliver: SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                // Two columns once there is room, for wide screens.
                sliver: SliverLayoutBuilder(
                  builder: (context, constraints) {
                    Widget card(int index) => IncidentCard(
                      page.items[index],
                      key: ValueKey(page.items[index].id),
                      onTap: () => context.go(
                        Routes.incident(
                          query.workspaceId,
                          page.items[index].id!,
                        ),
                        extra: page.items[index],
                      ),
                    );
                    return constraints.crossAxisExtent >= 640
                        ? SliverGrid.builder(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: AppSpacing.md,
                                  crossAxisSpacing: AppSpacing.md,
                                  mainAxisExtent: 144,
                                ),
                            itemCount: page.items.length,
                            itemBuilder: (_, index) => card(index),
                          )
                        : SliverList.separated(
                            itemCount: page.items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (_, index) => card(index),
                          );
                  },
                ),
              ),
            ),
          if (page.hasMore)
            SliverToBoxAdapter(
              child: ActionButton(
                style: ActionStyle.text,
                label: Strings.loadMore,
                onPressed: () => ref.read(provider.notifier).loadMore(),
              ),
            ),
          // Room for the report button, which floats over the list.
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      );
}
