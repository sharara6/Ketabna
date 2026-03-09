import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_avatar.dart';
import 'package:ketabna/core/widgets/premium_upgrade_modal.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/domain/models/user_model.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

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
                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header with gradient background
                      Container(
                        padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Theme.of(context).colorScheme.primaryContainer,
                              Theme.of(context).colorScheme.secondaryContainer,
                            ],
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: PremiumAvatar(
                                radius: 64,
                                photoUrl: userData.photoUrl,
                                isPremium: userData.isPremium,
                                backgroundColor: Theme.of(context).colorScheme.surface,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              (userData.displayName?.trim().isNotEmpty == true
                                      ? userData.displayName
                                      : null) ??
                                  authUser.phoneNumber ??
                                  '—',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                            if (userData.isPremium) ...[
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.workspace_premium,
                                    size: 20,
                                    color: Theme.of(context).colorScheme.tertiary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    t.premiumBadge,
                                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(context).colorScheme.tertiary,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Premium section: Upgrade card or Manage subscription
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: userData.isPremium
                            ? Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(Icons.workspace_premium,
                                              color: Theme.of(context).colorScheme.tertiary, size: 24),
                                          const SizedBox(width: 8),
                                          Text(
                                            t.premiumBadge,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                      if (userData.premiumExpiryDate != null) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          '${t.premiumExpiresOn} ${userData.premiumExpiryDate!.day}/${userData.premiumExpiryDate!.month}/${userData.premiumExpiryDate!.year}',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                      const SizedBox(height: 12),
                                      FilledButton.tonalIcon(
                                        onPressed: () {
                                          // Placeholder: Manage Subscription
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text(t.manageSubscription)),
                                          );
                                        },
                                        icon: const Icon(Icons.settings, size: 20),
                                        label: Text(t.manageSubscription),
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Card(
                                elevation: 1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: InkWell(
                                  onTap: () => showPremiumUpgradeModal(context, ref),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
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
                                          '${t.premiumBenefitsUnlimitedBooks} • ${t.premiumBenefitsUnlimitedClubs} • ${t.premiumBenefitsUnlimitedChats}',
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
                      // Stats cards
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  icon: Icons.menu_book_rounded,
                                  label: t.addBook,
                                  value: '${userData.booksCount}',
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  icon: Icons.swap_horiz_rounded,
                                  label: t.swapped,
                                  value: '${userData.swapsCount}',
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      // User info card
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                        child: Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (userData.city != null && userData.city!.isNotEmpty)
                                  _ProfileRow(
                                    label: t.city,
                                    value: userData.city!,
                                  ),
                                if (userData.neighborhood != null &&
                                    userData.neighborhood!.isNotEmpty)
                                  _ProfileRow(
                                    label: t.neighborhood,
                                    value: userData.neighborhood!,
                                  ),
                                if (userData.favoriteGenres.isNotEmpty)
                                  _ProfileRow(
                                    label: t.genres,
                                    value: userData.favoriteGenres
                                        .map((g) => t.genreOptionLabel(g))
                                        .join(', '),
                                  ),
                                if (userData.languages.isNotEmpty)
                                  _ProfileRow(
                                    label: t.languages,
                                    value: userData.languages
                                        .map((l) => t.languageOptionLabel(l))
                                        .join(', '),
                                  ),
                                if (userData.bio != null && userData.bio!.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  _ProfileRow(
                                    label: t.bio,
                                    value: userData.bio!,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Action buttons
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: () => context.push(AppRoutes.myBooks),
                              icon: const Icon(Icons.library_books, size: 20),
                              label: Text(t.myBooks),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () => context.push(AppRoutes.myClubs),
                              icon: const Icon(Icons.groups, size: 20),
                              label: Text(t.myClubs),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () => context.push(AppRoutes.conversations),
                              icon: const Icon(Icons.chat_bubble_outline, size: 20),
                              label: Text(t.messages),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            FilledButton.tonalIcon(
                              onPressed: () => context.push(AppRoutes.profileSetup),
                              icon: const Icon(Icons.edit, size: 20),
                              label: Text(t.editProfile),
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Card(
                              elevation: 1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.language,
                                      size: 20,
                                      color: Theme.of(context).colorScheme.primary,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      t.language,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const Spacer(),
                                    const LanguageSwitcher(forAppBar: false),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final authRepository =
                                    ref.read(authRepositoryProvider);
                                await authRepository.signOut();
                                if (context.mounted) {
                                  context.go(AppRoutes.login);
                                }
                              },
                              icon: const Icon(Icons.logout, size: 20),
                              label: Text(t.logout),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                foregroundColor: Theme.of(context).colorScheme.error,
                                side: BorderSide(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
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
        actions: const [LanguageSwitcher()],
      ),
      body: body,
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: color.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
