import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';

/// Shared layout constants for [ClubListCard] and [ClubListCardSkeleton].
abstract final class ClubListCardLayout {
  static const double bookInsetFromCardEdge = 8;
  static const double cardContentPaddingLeft = 20;
  static const double textInsetFromBookVertical = 10;
  static const double coverWidth = 86;
  static const double coverHeight = 129;
}

/// Book club row card: title + moderator + members, cover thumbnail (same as discover list).
///
/// On [MyClubsScreen], pass [showModerator]: false — user is a member; hide creator avatar/name.
class ClubListCard extends ConsumerWidget {
  const ClubListCard({
    super.key,
    required this.club,
    this.showModerator = true,
  });

  final BookClub club;
  final bool showModerator;

  String _creatorDisplayName(AsyncValue<UserModel?> async) {
    return async.maybeWhen(
      data: (user) {
        if (user == null) return '—';
        final d = user.displayName?.trim();
        if (d != null && d.isNotEmpty) return d;
        final p = user.phoneNumber?.trim();
        if (p != null && p.isNotEmpty) return p;
        final e = user.email.trim();
        if (e.isNotEmpty) return e;
        return '—';
      },
      orElse: () => '…',
    );
  }

  String _formatMemberCount(int n, String languageCode) {
    if (n < 1000) return '$n';
    try {
      return NumberFormat.compact(locale: languageCode).format(n);
    } catch (_) {
      return '$n';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);
    final metaStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w400,
      fontSize: 13,
    );

    Widget bottomMetaRow() {
      if (!showModerator) {
        return Row(
          children: [
            Icon(
              Icons.groups_outlined,
              size: 16,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              _formatMemberCount(club.memberCount, locale.languageCode),
              style: metaStyle,
            ),
          ],
        );
      }
      final creatorAsync = ref.watch(userDataByIdProvider(club.creatorId));
      final creator = creatorAsync.valueOrNull;
      final avatarUrl = creator?.photoUrl;
      final hasAvatar = avatarUrl != null && avatarUrl.isNotEmpty;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 12,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            foregroundImage: hasAvatar
                ? CachedNetworkImageProvider(avatarUrl)
                : null,
            child: !hasAvatar
                ? Icon(
                    Icons.person_rounded,
                    size: 16,
                    color: theme.colorScheme.onSurfaceVariant,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    _creatorDisplayName(creatorAsync),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.25,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 10),
                Text('·', style: metaStyle),
                const SizedBox(width: 10),
                Icon(
                  Icons.groups_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatMemberCount(club.memberCount, locale.languageCode),
                  style: metaStyle,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => context.push(AppRoutes.clubDetail(club.id)),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ClubListCardLayout.cardContentPaddingLeft,
            ClubListCardLayout.bookInsetFromCardEdge,
            ClubListCardLayout.bookInsetFromCardEdge,
            ClubListCardLayout.bookInsetFromCardEdge,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SizedBox(
                  height: ClubListCardLayout.coverHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: ClubListCardLayout.textInsetFromBookVertical,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          club.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            height: 1.45,
                            color: theme.colorScheme.onSurface,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        bottomMetaRow(),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(
                  left: ClubListCardLayout.bookInsetFromCardEdge,
                ),
                child: _ClubCoverSide(
                  club: club,
                  width: ClubListCardLayout.coverWidth,
                  height: ClubListCardLayout.coverHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClubCoverSide extends StatelessWidget {
  const _ClubCoverSide({
    required this.club,
    required this.width,
    required this.height,
  });

  final BookClub club;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: club.coverImageURL != null && club.coverImageURL!.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: club.coverImageURL!,
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, __) => SkeletonLoader(
                child: Container(
                  width: width,
                  height: height,
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
              errorWidget: (_, __, ___) => _coverPlaceholder(context),
            )
          : _coverPlaceholder(context),
    );
  }

  Widget _coverPlaceholder(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.menu_book_rounded,
        size: 32,
        color: Theme.of(context)
            .colorScheme
            .onSurfaceVariant
            .withValues(alpha: 0.6),
      ),
    );
  }
}

/// Compact club card for horizontal strips (My Clubs tab).
class ClubStripCard extends StatelessWidget {
  const ClubStripCard({super.key, required this.club});

  final BookClub club;

  static const double stripWidth = 112;
  /// Total card height — must fit inside the My Clubs horizontal list viewport.
  static const double stripHeight = 188;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(AppRoutes.clubDetail(club.id)),
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: stripWidth,
          height: stripHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: club.coverImageURL != null &&
                          club.coverImageURL!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: club.coverImageURL!,
                          width: stripWidth,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => SkeletonLoader(
                            child: Container(
                              color: theme.colorScheme.surfaceContainerHighest,
                            ),
                          ),
                          errorWidget: (_, __, ___) =>
                              _stripCoverPlaceholder(context),
                        )
                      : _stripCoverPlaceholder(context),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                club.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  fontSize: 12,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.groups_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${club.memberCount}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _stripCoverPlaceholder(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.menu_book_rounded,
          size: 28,
          color: Theme.of(context)
              .colorScheme
              .onSurfaceVariant
              .withValues(alpha: 0.6),
        ),
      ),
    );
  }
}

class ClubStripCardSkeleton extends StatelessWidget {
  const ClubStripCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;
    return SizedBox(
      width: ClubStripCard.stripWidth,
      height: ClubStripCard.stripHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SkeletonLoader(
              child: Container(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SkeletonLoader(
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SkeletonLoader(
            child: Container(
              height: 11,
              width: 48,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Placeholder row matching [ClubListCard] geometry (discover list loading state).
class ClubListCardSkeleton extends StatelessWidget {
  const ClubListCardSkeleton({
    super.key,
    this.showModerator = true,
  });

  final bool showModerator;

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Card(
      margin: const EdgeInsets.only(bottom: 24),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          ClubListCardLayout.cardContentPaddingLeft,
          ClubListCardLayout.bookInsetFromCardEdge,
          ClubListCardLayout.bookInsetFromCardEdge,
          ClubListCardLayout.bookInsetFromCardEdge,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                height: ClubListCardLayout.coverHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: ClubListCardLayout.textInsetFromBookVertical,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonLoader(
                        child: Container(
                          height: 24,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (showModerator)
                        Row(
                          children: [
                            SkeletonLoader(
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: surface,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SkeletonLoader(
                                child: Container(
                                  height: 14,
                                  decoration: BoxDecoration(
                                    color: surface,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        SkeletonLoader(
                          child: Container(
                            height: 14,
                            width: 120,
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(
                left: ClubListCardLayout.bookInsetFromCardEdge,
              ),
              child: SkeletonLoader(
                child: Container(
                  width: ClubListCardLayout.coverWidth,
                  height: ClubListCardLayout.coverHeight,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
