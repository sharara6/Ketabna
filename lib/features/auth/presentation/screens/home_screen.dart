import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_brand_assets.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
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
  late final PageController _bannerController;
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _bannerController = PageController();
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  List<({String title, String body, List<Color> colors})> _bannerSlides(
    AppStrings t,
  ) {
    return [
      (
        title: t.homeBannerSlide1Title,
        body: t.homeBannerSlide1Body,
        colors: const [
          Color(0xFFE3F2FD),
          Color(0xFFBBDEFB),
        ],
      ),
      (
        title: t.homeBannerSlide2Title,
        body: t.homeBannerSlide2Body,
        colors: const [
          Color(0xFFFFF3E0),
          Color(0xFFFFE0B2),
        ],
      ),
      (
        title: t.homeBannerSlide3Title,
        body: t.homeBannerSlide3Body,
        colors: const [
          Color(0xFFE8F5E9),
          Color(0xFFC8E6C9),
        ],
      ),
    ];
  }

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
                  padding: const EdgeInsetsDirectional.only(
                    top: 16,
                    bottom: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.screenHorizontal,
                        ),
                        child: _HomePromoBanner(
                          controller: _bannerController,
                          currentIndex: _bannerIndex,
                          onPageChanged: (i) =>
                              setState(() => _bannerIndex = i),
                          slides: _bannerSlides(t),
                        ),
                      ),
                      const SizedBox(height: 20),
                      myBooksAsync.when(
                        data: (myBooks) => _HomeHorizontalBooksSection(
                          title: t.profileMyCollectionSection,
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
                          title: t.homeSwapRecommendationsSection,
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
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.screenHorizontal,
                            vertical: 8,
                          ),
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
      color: Colors.white,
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Semantics(
          label: t.appTitle,
          child: Image.asset(
            AppBrandAssets.logoRaster,
            height: 36,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
        centerTitle: true,
      ),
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

class _HomePromoBanner extends StatelessWidget {
  const _HomePromoBanner({
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
    required this.slides,
  });

  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final List<({String title, String body, List<Color> colors})> slides;

  static const double _pageHeight = 148;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: _pageHeight,
            child: PageView.builder(
              controller: controller,
              onPageChanged: onPageChanged,
              itemCount: slides.length,
              itemBuilder: (context, index) {
                final slide = slides[index];
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: slide.colors,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 20,
                      end: 20,
                      top: 16,
                      bottom: 16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onSurface,
                                height: 1.15,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          slide.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(slides.length, (i) {
            final selected = i == currentIndex;
            return AnimatedContainer(
              duration: AppSpacing.durationMedium,
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: selected ? 20 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: selected
                    ? colorScheme.primary
                    : colorScheme.outline.withValues(alpha: 0.45),
              ),
            );
          }),
        ),
      ],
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenHorizontal,
          ),
          child: header,
        ),
        if (books.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            height: _HomeBookStripMetrics.rowHeight,
            width: double.infinity,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenHorizontal,
              ),
              // Android clipToPadding=false: items may scroll into the padded gutter to the screen edges.
              clipBehavior: Clip.none,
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
