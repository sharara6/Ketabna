import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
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

          return LayoutBuilder(
            builder: (context, constraints) {
              final sectionHeight = (constraints.maxHeight - 1) / 2;
              return Column(
                children: [
                  SizedBox(
                    height: sectionHeight,
                    child: _MyClubsHorizontalSection(
                      title: t.clubsCreated,
                      clubs: created,
                      emptyLabel: t.noClubsYet,
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                  SizedBox(
                    height: sectionHeight,
                    child: _MyClubsHorizontalSection(
                      title: t.clubsJoined,
                      clubs: joined,
                      emptyLabel: t.joinFirstBookClub,
                    ),
                  ),
                ],
              );
            },
          );
        },
        loading: () => LayoutBuilder(
          builder: (context, constraints) {
            final sectionHeight = (constraints.maxHeight - 1) / 2;
            return Column(
              children: [
                SizedBox(
                  height: sectionHeight,
                  child: _MyClubsHorizontalSectionSkeleton(title: t.clubsCreated),
                ),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.5),
                ),
                SizedBox(
                  height: sectionHeight,
                  child: _MyClubsHorizontalSectionSkeleton(title: t.clubsJoined),
                ),
              ],
            );
          },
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

class _MyClubsHorizontalSection extends StatelessWidget {
  const _MyClubsHorizontalSection({
    required this.title,
    required this.clubs,
    required this.emptyLabel,
  });

  final String title;
  final List<BookClub> clubs;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            14,
            AppSpacing.screenHorizontal,
            10,
          ),
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        Expanded(
          child: clubs.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screenHorizontal,
                    ),
                    child: Text(
                      emptyLabel,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : SizedBox(
                  height: ClubStripCard.stripHeight,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenHorizontal,
                      0,
                      AppSpacing.screenHorizontal,
                      0,
                    ),
                    clipBehavior: Clip.none,
                    itemCount: clubs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      return ClubStripCard(club: clubs[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }
}

class _MyClubsHorizontalSectionSkeleton extends StatelessWidget {
  const _MyClubsHorizontalSectionSkeleton({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            14,
            AppSpacing.screenHorizontal,
            10,
          ),
          child: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              height: ClubStripCard.stripHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenHorizontal,
                  0,
                  AppSpacing.screenHorizontal,
                  0,
                ),
                clipBehavior: Clip.none,
                itemCount: 4,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, __) => const ClubStripCardSkeleton(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyMyClubs extends ConsumerWidget {
  const _EmptyMyClubs({required this.t});

  final AppStrings t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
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
            Text(
              t.joinFirstBookClub,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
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
    );
  }
}
