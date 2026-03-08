import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/animated_list_item.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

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
    context.go(AppRoutes.addBook);
  }

  Future<void> _showFiltersSheet(BuildContext context, WidgetRef ref) async {
    final locale = ref.read(localeProvider);
    final t = AppStrings.get(locale);
    final filters = ref.read(swapFeedFiltersProvider);
    // Use local copies that can be modified independently
    String? selectedCity = filters.city;
    String? selectedGenre = filters.genre;
    String? selectedLanguage = filters.language;
    String? selectedCondition = filters.condition;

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
                            ref.read(swapFeedFiltersProvider.notifier).clearFilters();
                            Navigator.pop(context, true);
                          },
                          icon: const Icon(Icons.clear_all, size: 18),
                          label: Text(t.all),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: selectedCity,
                      decoration: InputDecoration(
                        labelText: t.city,
                        prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(t.all)),
                        ...AppConstants.egyptianCities.map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(t.cityOptionLabel(c)),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => selectedCity = v),
                    ),
                    const SizedBox(height: 12),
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
                    DropdownButtonFormField<String>(
                      value: selectedLanguage,
                      decoration: InputDecoration(
                        labelText: t.bookLanguageLabel,
                        prefixIcon: const Icon(Icons.language_outlined, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(t.all)),
                        ...AppConstants.bookLanguages.map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(t.bookLanguageOptionLabel(l)),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => selectedLanguage = v),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedCondition,
                      decoration: InputDecoration(
                        labelText: t.conditionLabel,
                        prefixIcon: const Icon(Icons.star_outline, size: 20),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                      ),
                      items: [
                        DropdownMenuItem(value: null, child: Text(t.all)),
                        ...AppConstants.bookConditions.map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(t.bookConditionOptionLabel(c)),
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(() => selectedCondition = v),
                    ),
                    const SizedBox(height: 24),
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
                              // Apply all filter changes at once
                              ref.read(swapFeedFiltersProvider.notifier)
                                ..setCity(selectedCity)
                                ..setGenre(selectedGenre)
                                ..setLanguage(selectedLanguage)
                                ..setCondition(selectedCondition);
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

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final booksAsync = ref.watch(swapFeedBooksProvider);
    final userData = ref.watch(currentUserDataProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final filters = ref.watch(swapFeedFiltersProvider);
              final hasActiveFilter = filters.city != null ||
                  filters.genre != null ||
                  filters.language != null ||
                  filters.condition != null;
              return IconButton(
                icon: Badge(
                  isLabelVisible: hasActiveFilter,
                  smallSize: 8,
                  child: const Icon(Icons.filter_list),
                ),
                onPressed: () => _showFiltersSheet(context, ref),
                tooltip: t.filter,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.groups_outlined),
            onPressed: () => context.go(AppRoutes.clubs),
            tooltip: t.bookClubs,
          ),
          IconButton(
            icon: const Icon(Icons.handshake_outlined),
            onPressed: () => context.push(AppRoutes.requests),
            tooltip: t.requests,
          ),
          // Messages icon with unread badge (top bar only; opens full screen)
          Consumer(
            builder: (context, ref, _) {
              final unreadCount = ref.watch(totalUnreadCountProvider);
              return IconButton(
                icon: Badge(
                  label: unreadCount > 0 ? Text('$unreadCount') : null,
                  isLabelVisible: unreadCount > 0,
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                onPressed: () => context.push(AppRoutes.conversations),
                tooltip: t.messages,
              );
            },
          ),
          const Spacer(),
          // Language switcher with better contrast
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.primaryContainer,
                width: 1,
              ),
            ),
            child: const LanguageSwitcher(),
          ),
          // Profile avatar button
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 8),
            child: IconButton(
              onPressed: () => context.go(AppRoutes.profile),
              tooltip: t.viewProfile,
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                backgroundImage: userData?.photoUrl != null &&
                        userData!.photoUrl!.isNotEmpty
                    ? CachedNetworkImageProvider(userData.photoUrl!)
                    : null,
                child: userData?.photoUrl == null || userData!.photoUrl!.isEmpty
                    ? Icon(
                        Icons.person,
                        size: 20,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                decoration: InputDecoration(
                  hintText: t.searchBooksHint,
                  hintStyle: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.6),
                  ),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(swapFeedFiltersProvider.notifier)
                                .setSearchQuery('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
                onChanged: (value) {
                  ref.read(swapFeedFiltersProvider.notifier).setSearchQuery(value);
                  setState(() {}); // Update to show/hide clear button
                },
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(swapFeedBooksProvider);
              },
              child: booksAsync.when(
                data: (List<BookModel> books) {
                  if (books.isEmpty) {
                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.5,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.menu_book_outlined,
                                size: 64,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                t.noBooksAvailable,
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
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.6,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return AnimatedListItem(
                        index: index,
                        child: _BookCard(book: book, t: t),
                      );
                    },
                  );
                },
                loading: () => const GridLoadingSkeleton(),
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
                        onPressed: () =>
                            ref.invalidate(swapFeedBooksProvider),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _onAddBook(context, ref),
        icon: const Icon(Icons.add, size: 24),
        label: Text(
          t.addBook,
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

class _BookCard extends StatelessWidget {
  const _BookCard({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    final locationText = [
      if (book.location.city.isNotEmpty) book.location.city,
      if (book.location.neighborhood.isNotEmpty) book.location.neighborhood,
    ].join(', ');

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.bookDetail(book.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Cover with gradient overlay
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'book-cover-${book.id}',
                    child: book.coverImageURL.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: book.coverImageURL,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => SkeletonLoader(
                              child: Container(
                                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                              ),
                            ),
                            errorWidget: (_, __, ___) => _coverPlaceholder(context),
                          )
                        : _coverPlaceholder(context),
                  ),
                  // Subtle gradient overlay for better text readability
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Condition badge
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        t.bookConditionOptionLabel(book.condition),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Book info
            Container(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  if (locationText.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant
                              .withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                      .withValues(alpha: 0.7),
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _coverPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.menu_book,
          size: 40,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
