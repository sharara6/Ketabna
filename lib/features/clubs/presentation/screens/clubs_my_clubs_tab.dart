import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/animated_list_item.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:ketabna/features/clubs/presentation/widgets/club_list_card.dart';

class ClubsMyClubsTab extends ConsumerWidget {
  const ClubsMyClubsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final myClubsAsync = ref.watch(myClubsProvider);
    final userId = ref.watch(currentUserProvider)?.uid;

    return ColoredBox(
      color: AppTheme.clubsListScreenBackground,
      child: myClubsAsync.when(
        data: (clubs) {
          if (clubs.isEmpty || userId == null) {
            return _EmptyMyClubs(t: t);
          }

          final created =
              clubs.where((club) => club.creatorId == userId).toList();
          final joined =
              clubs.where((club) => club.creatorId != userId).toList();

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myClubsProvider);
            },
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (created.isNotEmpty) ...[
                  SliverToBoxAdapter(child: _SectionHeader(title: t.clubsCreated)),
                  _ClubsSliverList(clubs: created),
                ],
                if (joined.isNotEmpty) ...[
                  SliverToBoxAdapter(child: _SectionHeader(title: t.clubsJoined)),
                  _ClubsSliverList(clubs: joined),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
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
          final message = isNetwork
              ? t.checkConnection
              : error.toString().replaceAll('Exception: ', '');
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

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        16,
        AppSpacing.screenHorizontal,
        8,
      ),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ClubsSliverList extends StatelessWidget {
  const _ClubsSliverList({required this.clubs});

  final List<BookClub> clubs;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final club = clubs[index];
            return AnimatedListItem(
              index: index,
              child: ClubListCard(club: club, showModerator: false),
            );
          },
          childCount: clubs.length,
        ),
      ),
    );
  }
}

class _EmptyMyClubs extends ConsumerWidget {
  const _EmptyMyClubs({required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(myClubsProvider);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.55,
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
                  onPressed: () => context.go(AppRoutes.clubs),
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
}
