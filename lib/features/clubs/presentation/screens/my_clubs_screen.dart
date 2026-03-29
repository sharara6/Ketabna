import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/animated_list_item.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:ketabna/features/clubs/presentation/widgets/club_list_card.dart';

/// Same geometry as profile menu / club detail: status bar + 38px, centered title, chevron back.
PreferredSizeWidget _myClubsAppBar(BuildContext context, AppStrings t) {
  const belowStatusInset = 38.0;
  const rowHeight = 48.0;
  const bottomPad = 12.0;

  final theme = Theme.of(context);
  final topPad = MediaQuery.paddingOf(context).top;
  final chevronBack = Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_right
      : Icons.chevron_left;
  final titleStyle = theme.textTheme.titleLarge?.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: theme.colorScheme.onSurface,
    height: 1.2,
  );
  final barHeight = topPad + belowStatusInset + rowHeight + bottomPad;

  return PreferredSize(
    preferredSize: Size.fromHeight(barHeight),
    child: Material(
      color: AppTheme.surfaceColor,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(
          top: topPad + belowStatusInset,
          left: AppSpacing.screenHorizontal,
          right: AppSpacing.screenHorizontal,
          bottom: bottomPad,
        ),
        child: SizedBox(
          height: rowHeight,
          child: Row(
            children: [
              IconButton(
                icon: Icon(chevronBack),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 48,
                  minHeight: 48,
                ),
              ),
              Expanded(
                child: Text(
                  t.myClubs,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: titleStyle,
                ),
              ),
              const SizedBox(width: 48, height: 48),
            ],
          ),
        ),
      ),
    ),
  );
}

class MyClubsScreen extends ConsumerWidget {
  const MyClubsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final myClubsAsync = ref.watch(myClubsProvider);

    return Scaffold(
      backgroundColor: AppTheme.clubsListScreenBackground,
      appBar: _myClubsAppBar(context, t),
      body: myClubsAsync.when(
        data: (clubs) {
          if (clubs.isEmpty) {
            return RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(myClubsProvider);
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height - 200,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: 80,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          t.noClubsYet,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          child: Text(
                            t.joinFirstBookClub,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        FilledButton.icon(
                          onPressed: () => context.push(AppRoutes.clubs),
                          icon: const Icon(Icons.explore_outlined),
                          label: Text(t.exploreClubs),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myClubsProvider);
            },
            child: ListView.builder(
              padding: AppSpacing.screenPage,
              itemCount: clubs.length,
              itemBuilder: (context, index) {
                final club = clubs[index];
                return AnimatedListItem(
                  index: index,
                  child: ClubListCard(club: club, showModerator: false),
                );
              },
            ),
          );
        },
        loading: () => ListView.builder(
          padding: AppSpacing.screenPage,
          itemCount: 5,
          itemBuilder: (context, index) =>
              const ClubListCardSkeleton(showModerator: false),
        ),
        error: (error, stack) {
          final isNetwork = error.toString().contains('SocketException') ||
              error.toString().contains('Connection') ||
              error.toString().contains('network');
          final message = isNetwork ? t.checkConnection : error.toString().replaceAll('Exception: ', '');
          return Center(
            child: Padding(
              padding: AppSpacing.screenPage,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isNetwork ? Icons.wifi_off_rounded : Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(myClubsProvider),
                    icon: const Icon(Icons.refresh),
                    label: Text(t.retry),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
