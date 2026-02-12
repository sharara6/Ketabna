import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/features/auth/data/repositories/auth_repository.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(t.viewProfile),
        actions: const [LanguageSwitcher()],
      ),
      body: authUser == null
          ? Center(
              child: Text(t.pleaseSignInAgain),
            )
          : userDataAsync.when(
              data: (UserModel? userData) {
                if (userData == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: CircleAvatar(
                          radius: 56,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          backgroundImage: userData.photoUrl != null &&
                                  userData.photoUrl!.isNotEmpty
                              ? CachedNetworkImageProvider(userData.photoUrl!)
                              : null,
                          child: userData.photoUrl == null ||
                                  userData.photoUrl!.isEmpty
                              ? Icon(
                                  Icons.person,
                                  size: 56,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 24),
                      _ProfileRow(
                        label: t.fullName,
                        value: (userData.displayName?.trim().isNotEmpty == true
                                ? userData.displayName
                                : null) ??
                            authUser.phoneNumber ??
                            '—',
                      ),
                      if (userData.city != null && userData.city!.isNotEmpty)
                        _ProfileRow(
                          label: t.city,
                          value: t.cityOptionLabel(userData.city!),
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
                      const SizedBox(height: 12),
                      Text(
                        t.bio,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userData.bio != null && userData.bio!.isNotEmpty
                            ? userData.bio!
                            : t.noBio,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton.icon(
                        onPressed: () => context.push(AppRoutes.profileSetup),
                        icon: const Icon(Icons.edit),
                        label: Text(t.editProfile),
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
                        icon: const Icon(Icons.logout),
                        label: Text(t.logout),
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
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
            ),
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(value, style: TextStyle(color: Colors.grey[700])),
        ],
      ),
    );
  }
}
