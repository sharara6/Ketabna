import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/widgets/language_switcher.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/premium_upgrade_modal.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/books/presentation/providers/books_provider.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';

/// Bottom nav has 6 slots: [Home] [Clubs] [FAB] [Messages] [Requests] [Profile].
/// Branch indices: 0=Home, 1=Clubs, 2=Messages, 3=Requests, 4=Profile. FAB at nav index 2.
class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({
    super.key,
    required this.navigationShell,
    required this.state,
  });

  final StatefulNavigationShell navigationShell;
  final GoRouterState state;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  /// Branch index 0..3 from path. FAB is nav index 2, so nav index = branch < 2 ? branch : branch + 1.
  int get _currentBranchIndex => _branchIndexFromPath(widget.state.matchedLocation);

  int _branchIndexFromPath(String path) {
    if (path.startsWith(AppRoutes.home) || path == AppRoutes.home) return 0;
    if (path.startsWith(AppRoutes.clubs) || path == AppRoutes.clubs) return 1;
    if (path.startsWith(AppRoutes.conversations) ||
        path == AppRoutes.conversations) return 2;
    if (path.startsWith(AppRoutes.requests) || path == AppRoutes.requests) return 3;
    if (path.startsWith(AppRoutes.profile) || path == AppRoutes.profile) return 4;
    if (path.startsWith(AppRoutes.bookDetailPath)) return 0;
    if (path.startsWith(AppRoutes.clubDetailPath) ||
        path.startsWith(AppRoutes.createClub) ||
        path.startsWith(AppRoutes.myClubs) ||
        path.startsWith(AppRoutes.discussionThreadPath)) return 1;
    if (path.startsWith(AppRoutes.chatPath)) return 2;
    return 0;
  }

  /// Nav bar selected index: 0, 1, 2=FAB, 3, 4. So branch 0->0, 1->1, 2->3, 3->4.
  int get _selectedNavIndex =>
      _currentBranchIndex < 2 ? _currentBranchIndex : _currentBranchIndex + 1;

  void _onTap(int navIndex) {
    if (navIndex == 2) {
      // FAB: Add Book
      final userData = ref.read(currentUserDataProvider).valueOrNull;
      if (userData == null) return;
      final atLimit = !userData.isPremium &&
          userData.booksCount >= AppConstants.freeUserBookLimit;
      if (atLimit) {
        showPremiumUpgradeModal(context, ref);
        return;
      }
      context.push(AppRoutes.addBook);
      return;
    }
    final branchIndex = navIndex < 2 ? navIndex : navIndex - 1;
    widget.navigationShell.goBranch(branchIndex, initialLocation: true);
  }

  void _onSearchTap() {
    final t = AppStrings.get(ref.read(localeProvider));
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.searchBooksHint),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: t.globalSearchHint,
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
          onSubmitted: (value) {
            ref.read(swapFeedFiltersProvider.notifier).setSearchQuery(value);
            Navigator.pop(ctx);
            context.go(AppRoutes.home);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t.cancel),
          ),
          FilledButton(
            onPressed: () {
              ref.read(swapFeedFiltersProvider.notifier).setSearchQuery(controller.text);
              Navigator.pop(ctx);
              context.go(AppRoutes.home);
            },
            child: Text(t.ok),
          ),
        ],
      ),
    );
  }

  void _onFilterTap() {
    HomeScreen.showSwapFeedFilterSheet(context, ref);
  }

  void _onNotificationsTap() {
    final t = AppStrings.get(ref.read(localeProvider));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(t.notificationsComingSoon)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final theme = Theme.of(context);

    final titles = [t.appTitle, t.navTabClubs, t.messages, t.requests, t.navTabProfile];
    final title = _currentBranchIndex < titles.length
        ? titles[_currentBranchIndex]
        : t.appTitle;

    return MainShellScope(
      inShell: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: _onSearchTap,
              tooltip: t.searchBooksHint,
            ),
            if (_currentBranchIndex == 0)
              Consumer(
                builder: (context, ref, _) {
                  final filters = ref.watch(swapFeedFiltersProvider);
                  final hasFilter = filters.city != null ||
                      filters.genre != null ||
                      filters.language != null ||
                      filters.condition != null;
                  return IconButton(
                    icon: Badge(
                      isLabelVisible: hasFilter,
                      smallSize: 8,
                      child: const Icon(Icons.filter_list),
                    ),
                    onPressed: _onFilterTap,
                    tooltip: t.filter,
                  );
                },
              ),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: _onNotificationsTap,
              tooltip: t.notifications,
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: LanguageSwitcher(forAppBar: false),
            ),
          ],
        ),
        body: widget.navigationShell,
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: SafeArea(
            child: SizedBox(
              height: 72,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_outlined,
                    selectedIcon: Icons.home_rounded,
                    label: t.navTabHome,
                    selected: _selectedNavIndex == 0,
                    onTap: () => _onTap(0),
                  ),
                  _NavItem(
                    icon: Icons.groups_outlined,
                    selectedIcon: Icons.groups_rounded,
                    label: t.navTabClubs,
                    selected: _selectedNavIndex == 1,
                    onTap: () => _onTap(1),
                  ),
                  _FABNavItem(
                    icon: Icons.add,
                    label: t.addBook,
                    onTap: () => _onTap(2),
                  ),
                  _NavItem(
                    icon: Icons.chat_bubble_outline,
                    selectedIcon: Icons.chat_bubble_rounded,
                    label: t.messages,
                    selected: _selectedNavIndex == 3,
                    onTap: () => _onTap(3),
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final pendingCount = ref.watch(pendingReceivedCountProvider).valueOrNull ?? 0;
                      return _NavItem(
                        icon: Icons.swap_horiz,
                        selectedIcon: Icons.swap_horiz,
                        label: t.requests,
                        selected: _selectedNavIndex == 4,
                        onTap: () => _onTap(4),
                        badgeCount: pendingCount,
                      );
                    },
                  ),
                  _NavItem(
                    icon: Icons.person_outline,
                    selectedIcon: Icons.person_rounded,
                    label: t.navTabProfile,
                    selected: _selectedNavIndex == 5,
                    onTap: () => _onTap(5),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    final iconWidget = Icon(selected ? selectedIcon : icon, size: 26, color: color);
    final iconWithBadge = badgeCount > 0
        ? Badge(
            label: Text('$badgeCount'),
            isLabelVisible: true,
            child: iconWidget,
          )
        : iconWidget;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconWithBadge,
              const SizedBox(height: 4),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FABNavItem extends StatelessWidget {
  const _FABNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Material(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(16),
            elevation: 2,
            shadowColor: theme.colorScheme.primary.withValues(alpha: 0.4),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Icon(icon, color: theme.colorScheme.onPrimary, size: 28),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
