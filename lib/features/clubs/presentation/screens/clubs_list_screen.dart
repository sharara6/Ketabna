import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/animated_list_item.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/clubs/domain/models/book_club_model.dart';
import 'package:ketabna/features/clubs/presentation/providers/clubs_provider.dart';
import 'package:ketabna/features/clubs/presentation/widgets/club_list_card.dart';

class ClubsListScreen extends ConsumerStatefulWidget {
  const ClubsListScreen({super.key});

  @override
  ConsumerState<ClubsListScreen> createState() => _ClubsListScreenState();
}

class _ClubsListScreenState extends ConsumerState<ClubsListScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _showFiltersSheet(BuildContext context, WidgetRef ref) async {
    final locale = ref.read(localeProvider);
    final t = AppStrings.get(locale);
    final filters = ref.read(clubFiltersProvider);
    
    // Use local copies for modal state
    String? selectedGenre = filters.genre;
    String? selectedLanguage = filters.language;

    final cleared = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Handle bar
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t.filter,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            ref.read(clubFiltersProvider.notifier).clearFilters();
                            Navigator.pop(context, true);
                          },
                          icon: const Icon(Icons.clear_all, size: 18),
                          label: Text(t.all),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Genre filter
                    DropdownButtonFormField<String>(
                      value: selectedGenre,
                      decoration: InputDecoration(
                        labelText: t.genres,
                        prefixIcon: const Icon(Icons.category_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(t.all)),
                        ...AppConstants.bookGenres.map(
                          (g) => DropdownMenuItem(
                            value: g,
                            child: Text(t.genreOptionLabel(g)),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => selectedGenre = v),
                    ),
                    const SizedBox(height: 12),
                    // Language filter
                    DropdownButtonFormField<String>(
                      value: selectedLanguage,
                      decoration: InputDecoration(
                        labelText: t.clubLanguageFieldLabel,
                        prefixIcon: const Icon(Icons.language_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(t.all)),
                        ...AppConstants.clubLanguages.map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(t.clubLanguageOptionLabel(l)),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => selectedLanguage = v),
                    ),
                    const SizedBox(height: 24),
                    // Action buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context, false),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(t.cancel),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              // Apply filters
                              ref.read(clubFiltersProvider.notifier)
                                ..setGenre(selectedGenre)
                                ..setLanguage(selectedLanguage);
                              Navigator.pop(context, false);
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            child: Text(t.ok),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
    
    if (cleared == true) {
      _searchController.clear();
    }
  }

  void _onCreateClub(BuildContext context, WidgetRef ref) {
    final userData = ref.read(currentUserDataProvider).valueOrNull;
    if (userData == null) return;

    if (!userData.isPremium) {
      showPremiumTrialModal(
        context,
        ref,
        trigger: TrialTrigger.createClub,
        onActivated: () => context.push(AppRoutes.createClub),
      );
      return;
    }
    context.push(AppRoutes.createClub);
  }

  Widget _buildBody(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final clubsAsync = ref.watch(publicClubsProvider);
    final searchFieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(29),
      borderSide: BorderSide.none,
    );
    final theme = Theme.of(context);
    final searchHintColor =
        theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);

    return ColoredBox(
      color: AppTheme.clubsListScreenBackground,
      child: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenHorizontal,
              12,
              AppSpacing.screenHorizontal,
              8,
            ),
            child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                decoration: InputDecoration(
                  hintText: 'Search clubs...',
                  hintStyle: TextStyle(color: searchHintColor),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: searchHintColor,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(clubFiltersProvider.notifier)
                                .setSearchQuery('');
                          },
                        )
                      : null,
                  border: searchFieldBorder,
                  enabledBorder: searchFieldBorder,
                  focusedBorder: searchFieldBorder,
                  disabledBorder: searchFieldBorder,
                  errorBorder: searchFieldBorder,
                  focusedErrorBorder: searchFieldBorder,
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onChanged: (value) {
                  ref.read(clubFiltersProvider.notifier).setSearchQuery(value);
                  setState(() {}); // Update to show/hide clear button
                },
              ),
          ),
          // Clubs list
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(publicClubsProvider);
              },
              child: clubsAsync.when(
                data: (List<BookClub> clubs) {
                  if (clubs.isEmpty) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.groups_outlined,
                                size: 64,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No clubs available',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: AppSpacing.screenPage,
                    itemCount: clubs.length,
                    itemBuilder: (context, index) {
                      final club = clubs[index];
                      return AnimatedListItem(
                        index: index,
                        child: ClubListCard(club: club),
                      );
                    },
                  );
                },
                loading: () => ListView.builder(
                  padding: AppSpacing.screenPage,
                  itemCount: 5,
                  itemBuilder: (context, index) => const ClubListCardSkeleton(),
                ),
                error: (err, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        err.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(publicClubsProvider),
                        child: Text(t.retry),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (MainShellScope.isInShell(context)) {
      return SizedBox.expand(child: _buildBody(context));
    }
    final t = AppStrings.get(ref.watch(localeProvider));
    return Scaffold(
      backgroundColor: AppTheme.clubsListScreenBackground,
      appBar: AppBar(
        title: Text(t.navTabClubs),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFiltersSheet(context, ref),
            tooltip: t.filter,
          ),
        ],
      ),
      body: _buildBody(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _onCreateClub(context, ref),
        icon: const Icon(Icons.add, size: 24),
        label: Text(
          'Create Club',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
