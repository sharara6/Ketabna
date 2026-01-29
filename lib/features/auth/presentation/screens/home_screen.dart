import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/auth/data/repositories/auth_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.value;
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          const LanguageSwitcher(),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authRepository = ref.read(authRepositoryProvider);
              await authRepository.signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.book_outlined,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              t.welcome,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            if (user != null)
              Text(
                '${t.loggedInAs}${user.email}',
                style: TextStyle(color: Colors.grey[600]),
              ),
            const SizedBox(height: 32),
            Text(
              t.comingSoon,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
