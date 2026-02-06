import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  void _onAddBook(BuildContext context, WidgetRef ref) {
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (userData == null) return;
    final isPremium = userData.isPremium;
    final booksCount = userData.booksCount;
    final atLimit =
        !isPremium && booksCount >= AppConstants.freeUserBookLimit;
    final t = AppStrings.get(ref.read(localeProvider));

    if (atLimit) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(t.upgradeToPremium),
          content: Text(t.upgradeToPremiumForUnlimitedBooks),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: Text(t.ok),
            ),
          ],
        ),
      );
      return;
    }
    context.push(AppRoutes.addBook);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    final colorScheme = Theme.of(context).colorScheme;
    final primary = colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: const [LanguageSwitcher()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _onAddBook(context, ref),
        icon: const Icon(Icons.add),
        label: Text(t.addBook),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.menu_book_rounded,
                  size: 64,
                  color: primary.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                t.welcome,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
              ),
              if (user != null) ...[
                const SizedBox(height: 8),
                Text(
                  '${t.loggedInAs}${user.phoneNumber ?? user.email ?? ''}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              Text(
                t.comingSoon,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.push(AppRoutes.profile),
                  icon: const Icon(Icons.person_outline_rounded, size: 22),
                  label: Text(t.viewProfile),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => context.push(AppRoutes.profileSetup),
                  icon: const Icon(Icons.edit_rounded, size: 22),
                  label: Text(t.editProfile),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
