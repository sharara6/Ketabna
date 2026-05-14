import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';
import 'package:ketabna/core/widgets/premium_upgrade_modal.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';

const String _kProfileMarkerAsset = 'android/app/assets/marker.svg';
const String _kProfileLanguageAsset = 'android/app/assets/langauge (1).svg';
const String _kProfileSwapAsset = 'android/app/assets/Swap.svg';

String? _formatProfileAddress(UserModel user, AppStrings t) {
  final parts = <String>[];
  final n = user.neighborhood?.trim();
  final c = user.city?.trim();
  if (n != null && n.isNotEmpty) parts.add(t.neighborhoodOptionLabel(n));
  if (c != null && c.isNotEmpty) parts.add(t.cityOptionLabel(c));
  if (parts.isEmpty) return null;
  return parts.join(', ');
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final userDataAsync = ref.watch(currentUserDataProvider);
    final authUser = ref.watch(currentUserProvider);

    final body = authUser == null
          ? Center(
              child: Text(t.pleaseSignInAgain),
            )
          : userDataAsync.when(
              data: (UserModel? userData) {
                if (userData == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final profileAddressLine = _formatProfileAddress(userData, t);
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header (no tinted gradient — neutral surface)
                      Container(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          28,
                          AppSpacing.screenHorizontal,
                          32,
                        ),
                        color: Theme.of(context).colorScheme.surface,
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 12,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: PremiumAvatar(
                                radius: 64,
                                photoUrl: userData.photoUrl,
                                backgroundColor:
                                    Theme.of(context).colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                Text(
                                  (userData.displayName?.trim().isNotEmpty == true
                                          ? userData.displayName
                                          : null) ??
                                      authUser.phoneNumber ??
                                      '—',
                                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                                if (userData.isPremium) const PremiumBadgeInline(size: 22),
                              ],
                            ),
                            if (userData.isTrial &&
                                userData.premiumExpiresAt != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                t.premiumTrialBadgeLabel,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.tertiary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ] else if (userData.isPremium) ...[
                              const SizedBox(height: 6),
                              Text(
                                t.premiumBadge,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.tertiary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                            _ProfileHeaderMetaBlock(
                              profileAddressLine: profileAddressLine,
                              userData: userData,
                              t: t,
                            ),
                          ],
                        ),
                      ),
                      if (!userData.isPremium) ...[
                        const SizedBox(height: 16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
                          child: Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () => showPremiumUpgradeModal(context, ref),
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: AppSpacing.screenPage,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.workspace_premium_outlined,
                                            color: Theme.of(context).colorScheme.primary, size: 24),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            t.upgradeToPremiumCardTitle,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${t.premiumBenefitsUnlimitedBooks} • ${t.premiumBenefitsUnlimitedClubs}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '${t.premiumPriceMonthly} / ${t.premiumPriceYearly}',
                                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ] else
                        const SizedBox(height: 16),
                      if (userData.isTrial && userData.premiumExpiresAt != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenHorizontal,
                            0,
                            AppSpacing.screenHorizontal,
                            16,
                          ),
                          child: Text(
                            t.trialDaysLeftLabel(
                              ref
                                  .read(premiumTrialServiceProvider)
                                  .trialDaysRemaining(userData.premiumExpiresAt),
                            ),
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  color: Theme.of(context).colorScheme.tertiary,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      if (userData.favoriteGenres.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.screenHorizontal,
                            0,
                            AppSpacing.screenHorizontal,
                            0,
                          ),
                          child: _ProfileFavoriteGenresSection(
                            genres: userData.favoriteGenres,
                            t: t,
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenHorizontal,
                          0,
                          AppSpacing.screenHorizontal,
                          0,
                        ),
                        child: Consumer(
                          builder: (context, ref, _) {
                            final books = ref.watch(myBooksProvider).valueOrNull ?? <BookModel>[];
                            return _ProfileMyCollectionSection(
                              t: t,
                              books: books,
                              titleWithCount: '${t.profileMyCollectionSection} (${books.length})',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (userData.bio != null && userData.bio!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                          ),
                          child: Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: _ProfileRow(
                                label: t.bio,
                                value: userData.bio!,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                    ],
                  ),
                );
              },
              loading: () => const ProfileSkeleton(),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(err.toString()),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(currentUserDataProvider),
                      child: Text(t.retry),
                    ),
                  ],
                ),
              ),
    );

    if (MainShellScope.isInShell(context)) return body;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.viewProfile),
      ),
      body: body,
    );
  }
}

class _ProfileHeaderMetaBlock extends StatelessWidget {
  const _ProfileHeaderMetaBlock({
    required this.profileAddressLine,
    required this.userData,
    required this.t,
  });

  final String? profileAddressLine;
  final UserModel userData;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final lines = <Widget>[
      if (profileAddressLine != null)
        _ProfileHeaderMetaLine(
          assetPath: _kProfileMarkerAsset,
          text: profileAddressLine!,
        ),
      if (userData.languages.isNotEmpty)
        _ProfileHeaderMetaLine(
          assetPath: _kProfileLanguageAsset,
          text: userData.languages.map((l) => t.languageOptionLabel(l)).join(', '),
        ),
      _ProfileHeaderMetaLine(
        assetPath: _kProfileSwapAsset,
        text: '${userData.swapsCount} ${t.swapped}',
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12),
        for (var i = 0; i < lines.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          lines[i],
        ],
      ],
    );
  }
}

class _ProfileFavoriteGenresSection extends StatelessWidget {
  const _ProfileFavoriteGenresSection({
    required this.genres,
    required this.t,
  });

  final List<String> genres;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline.withValues(alpha: 0.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.profileFavoriteGenresSection,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.onSurface,
              ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < genres.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: outline, width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text(
                      t.genreOptionLabel(genres[i]),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileMyCollectionSection extends ConsumerWidget {
  const _ProfileMyCollectionSection({
    required this.t,
    required this.books,
    required this.titleWithCount,
  });

  static const double _coverW = 108;
  static const double _coverH = 162;
  static const double _addW = 112;

  final AppStrings t;
  final List<BookModel> books;
  final String titleWithCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addInk = Theme.of(context).colorScheme.onSurface;
    final addSquareBg = addInk.withValues(alpha: 0.06);
    const dashColor = Color(0xFFE5E5E5);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => context.push(AppRoutes.myBooks),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    titleWithCount,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                ),
                Icon(
                  AppIcons.forward,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: _coverH,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 1 + books.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      final userData = ref.read(currentUserDataProvider).valueOrNull;
                      if (userData == null) return;
                      final atLimit = !userData.isPremium &&
                          userData.booksCount >= AppConstants.freeUserBookLimit;
                      if (atLimit) {
                        showPremiumTrialModal(
                          context,
                          ref,
                          trigger: TrialTrigger.bookLimit,
                          onActivated: () => context.push(AppRoutes.addBook),
                        );
                        return;
                      }
                      context.push(AppRoutes.addBook);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: CustomPaint(
                      painter: const _DashedRoundRectPainter(
                        color: dashColor,
                        borderRadius: 12,
                        strokeWidth: 1.2,
                      ),
                      child: SizedBox(
                        width: _addW,
                        height: _coverH,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: addSquareBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.add_rounded, color: addInk, size: 26),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                t.profileAddNewBook,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                      color: addInk,
                                      fontWeight: FontWeight.w600,
                                      height: 1.2,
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
              final book = books[index - 1];
              return Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push(AppRoutes.bookDetail(book.id)),
                  borderRadius: BorderRadius.circular(10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: _coverW,
                      height: _coverH,
                      child: book.coverImageURL.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: book.coverImageURL,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => SkeletonLoader(
                                child: Container(
                                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                ),
                              ),
                              errorWidget: (_, __, ___) => _collectionCoverPlaceholder(context),
                            )
                          : _collectionCoverPlaceholder(context),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  static Widget _collectionCoverPlaceholder(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.menu_book_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Dashed stroke along a rounded rectangle (no extra package).
class _DashedRoundRectPainter extends CustomPainter {
  const _DashedRoundRectPainter({
    required this.color,
    this.borderRadius = 12,
    this.strokeWidth = 1.2,
  });

  final Color color;
  final double borderRadius;
  final double strokeWidth;

  static const double _dashLength = 5;
  static const double _gapLength = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final half = strokeWidth / 2;
    final rr = borderRadius > half ? borderRadius - half : borderRadius;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(half, half, size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(rr),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = dist + _dashLength;
        final clampedEnd = end > metric.length ? metric.length : end;
        canvas.drawPath(metric.extractPath(dist, clampedEnd), paint);
        dist = end + _gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRoundRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.strokeWidth != strokeWidth;
}

/// Icon + text under the profile name (no section title).
class _ProfileHeaderMetaLine extends StatelessWidget {
  const _ProfileHeaderMetaLine({
    required this.assetPath,
    required this.text,
  });

  final String assetPath;
  final String text;

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: SvgPicture.asset(
            assetPath,
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
          ),
        ),
      ],
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}
