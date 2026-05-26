import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/app_language_bottom_sheet.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/utils/app_icons.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Logout row accent (matches phone verification error red).
const Color _logoutActionColor = Color(0xFFF34747);

/// Profile tab overflow (⋯): shortcuts and settings.
class ProfileMenuScreen extends ConsumerWidget {
  const ProfileMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final theme = Theme.of(context);
    final chevronColor = theme.colorScheme.onSurfaceVariant;
    final userData = ref.watch(currentUserDataProvider).valueOrNull;

    Widget rowTile({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: Icon(AppIcons.forward, color: chevronColor),
        onTap: onTap,
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: buildDetailScreenAppBar(
        context,
        title: t.profileMenuTitle,
        onBackPressed: () => context.pop(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          8,
          AppSpacing.screenHorizontal,
          8,
        ),
        children: [
          rowTile(
            icon: Icons.library_books_outlined,
            label: t.myBooks,
            onTap: () {
              final router = GoRouter.of(context);
              router.pop();
              router.push(AppRoutes.myBooks);
            },
          ),
          rowTile(
            icon: Icons.edit_outlined,
            label: t.editProfile,
            onTap: () {
              final router = GoRouter.of(context);
              router.pop();
              router.push(AppRoutes.profileSetup);
            },
          ),
          rowTile(
            icon: Icons.groups_outlined,
            label: t.myClubs,
            onTap: () {
              final router = GoRouter.of(context);
              router.pop();
              router.go(AppRoutes.clubsWithTab('my'));
            },
          ),
          ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(t.subscription),
            trailing: Text(
              userData?.isTrial == true
                  ? t.trialDaysLeftLabel(
                      ref
                          .read(premiumTrialServiceProvider)
                          .trialDaysRemaining(userData?.premiumExpiresAt),
                    )
                  : (userData?.isPremium == true ? t.premiumBadge : t.planFree),
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () async {
              final messenger = ScaffoldMessenger.maybeOf(context);
              final router = GoRouter.of(context);
              final uid = ref.read(currentUserProvider)?.uid;
              if (uid != null && (userData?.isTrial == true || userData?.trialEnded == true)) {
                await ref.read(premiumTrialServiceProvider).joinWaitlist(
                      uid: uid,
                      email: userData?.email,
                    );
                messenger?.showSnackBar(
                  SnackBar(content: Text(t.joinWaitlist)),
                );
                router.pop();
                return;
              }
              router.pop();
              messenger?.showSnackBar(SnackBar(content: Text(t.manageSubscription)));
            },
          ),
          const Divider(height: 24),
          rowTile(
            icon: Icons.block,
            label: t.blockedUsers,
            onTap: () {
              final router = GoRouter.of(context);
              router.pop();
              router.push(AppRoutes.blockedUsers);
            },
          ),
          rowTile(
            icon: Icons.privacy_tip_outlined,
            label: t.phonePrivacyPolicyLabel,
            onTap: () => _openPrivacyPolicy(context, ref, t),
          ),
          rowTile(
            icon: Icons.language_outlined,
            label: t.language,
            onTap: () => showAppLanguageBottomSheet(context),
          ),
          const Divider(height: 24),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: _logoutActionColor),
            title: Text(
              t.logout,
              style: theme.textTheme.titleMedium?.copyWith(
                color: _logoutActionColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            onTap: () async {
              final router = GoRouter.of(context);
              final authRepository = ref.read(authRepositoryProvider);
              await authRepository.signOut();
              if (context.mounted) {
                router.go(AppRoutes.login);
              }
            },
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Future<void> _openPrivacyPolicy(
    BuildContext context,
    WidgetRef ref,
    AppStrings t,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final router = GoRouter.of(context);
    final uri = Uri.parse(AppConstants.privacyPolicyUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    router.pop();
    if (!ok && messenger != null) {
      messenger.showSnackBar(SnackBar(content: Text(t.couldNotOpenLink)));
    }
  }
}
