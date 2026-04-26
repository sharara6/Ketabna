import 'package:cached_network_image/cached_network_image.dart';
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
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';
import 'package:ketabna/core/widgets/skeleton_loader.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';

void _homeOnAddBook(BuildContext context, WidgetRef ref) {
  final userData = ref.read(currentUserDataProvider).valueOrNull;
  if (userData == null) return;
  final isPremium = userData.isPremium;
  final booksCount = userData.booksCount;
  final atLimit = !isPremium && booksCount >= AppConstants.freeUserBookLimit;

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
}

class _HomeBookStripMetrics {
  static const double coverW = 108;
  static const double coverH = 162;
  static const double rowHeight = coverH + 8 + 40 + 4 + 18;

  _HomeBookStripMetrics._();
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final myBooksAsync = ref.watch(myBooksProvider);
    final swapFeedAsync = ref.watch(swapFeedBooksProvider);

    Widget homeScrollable() {
      return RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myBooksProvider);
          ref.invalidate(swapFeedBooksProvider);
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenHorizontal,
                    16,
                    AppSpacing.screenHorizontal,
                    24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      myBooksAsync.when(
                        data: (myBooks) => _HomeHorizontalBooksSection(
                          title:
                              '${t.profileMyCollectionSection} (${myBooks.length})',
                          books: myBooks,
                          t: t,
                          onHeaderTap: () => context.push(AppRoutes.myBooks),
                        ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 20),
                      swapFeedAsync.when(
                        data: (othersBooks) => _HomeHorizontalBooksSection(
                          title:
                              '${t.homeSwapRecommendationsSection} (${othersBooks.length})',
                          books: othersBooks,
                          t: t,
                          onHeaderTap: null,
                        ),
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        error: (err, _) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.homeSwapRecommendationsSection,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                err.toString(),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.error,
                                    ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    ref.invalidate(swapFeedBooksProvider),
                                child: Text(t.retry),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    final framedHome = ColoredBox(
      color: AppTheme.homeScreenBackground,
      child: Column(
        children: [
          Expanded(child: homeScrollable()),
        ],
      ),
    );

    if (MainShellScope.isInShell(context)) {
      return framedHome;
    }
    return Scaffold(
      backgroundColor: AppTheme.homeScreenBackground,
      appBar: AppBar(title: Text(t.appTitle)),
      body: framedHome,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _homeOnAddBook(context, ref),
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

/// Shared horizontal strip: optional tappable header (chevron) + same card style as profile/home my books.
class _HomeHorizontalBooksSection extends StatelessWidget {
  const _HomeHorizontalBooksSection({
    required this.title,
    required this.books,
    required this.t,
    this.onHeaderTap,
  });

  final String title;
  final List<BookModel> books;
  final AppStrings t;
  final VoidCallback? onHeaderTap;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface,
        );

    final headerRow = Row(
      children: [
        Expanded(
          child: Text(title, style: titleStyle),
        ),
        if (onHeaderTap != null)
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.chevron_left
                : Icons.chevron_right,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
      ],
    );

    final header = onHeaderTap != null
        ? InkWell(
            onTap: onHeaderTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: headerRow,
            ),
          )
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: headerRow,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        if (books.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: _HomeBookStripMetrics.rowHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: books.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                return _HomeMyBookStripItem(book: books[index], t: t);
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _HomeMyBookStripItem extends StatelessWidget {
  const _HomeMyBookStripItem({required this.book, required this.t});

  final BookModel book;
  final AppStrings t;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(AppRoutes.bookDetail(book.id)),
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: _HomeBookStripMetrics.coverW,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  height: _HomeBookStripMetrics.coverH,
                  width: _HomeBookStripMetrics.coverW,
                  child: book.coverImageURL.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: book.coverImageURL,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => SkeletonLoader(
                            child: Container(
                              color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            ),
                          ),
                          errorWidget: (_, __, ___) => _stripCoverPlaceholder(context),
                        )
                      : _stripCoverPlaceholder(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                t.bookConditionOptionLabel(book.condition),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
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
          Icons.menu_book_outlined,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
