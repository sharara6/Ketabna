import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/widgets/app_brand_logo.dart';
import 'package:ketabna/core/constants/app_constants.dart';
import 'package:ketabna/core/constants/nav_bar_assets.dart';
import 'package:ketabna/core/l10n/app_strings.dart';
import 'package:ketabna/core/providers/locale_provider.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/theme/app_theme.dart';
import 'package:ketabna/core/widgets/detail_screen_app_bar.dart';
import 'package:ketabna/core/widgets/main_shell_scope.dart';
import 'package:ketabna/core/widgets/offline_banner.dart';
import 'package:ketabna/core/widgets/premium_trial_modal.dart';
import 'package:ketabna/core/widgets/unread_indicator.dart';
import 'package:ketabna/core/services/premium_trial_service.dart';
import 'package:ketabna/core/services/notification_service.dart';
import 'package:ketabna/features/auth/presentation/providers/auth_provider.dart';
import 'package:ketabna/features/messaging/presentation/providers/messaging_provider.dart';
import 'package:ketabna/features/notifications/presentation/providers/notification_highlight_provider.dart';
import 'package:ketabna/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:ketabna/features/swap_requests/presentation/providers/swap_requests_provider.dart';

/// Bottom nav: [Home] [Clubs] [FAB] [Requests] [Profile]. Messages opens from home app bar.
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
  bool _shownTrialEndedModal = false;
  bool _checkingTrialState = false;
  bool _notificationServiceInitialized = false;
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

  /// Slots: 0 Home, 1 Clubs, 2 FAB, 3 Requests, 4 Profile. (Messages is not in the bar.)
  bool _isBottomNavSlotSelected(int slotIndex) {
    final b = _currentBranchIndex;
    return switch (slotIndex) {
      0 => b == 0,
      1 => b == 1,
      3 => b == 3,
      4 => b == 4,
      _ => false,
    };
  }

  void _onTap(int navIndex) {
    if (navIndex == 2) {
      // FAB: Add Book
      final userData = ref.read(currentUserDataProvider).valueOrNull;
      if (userData == null) return;
      final atLimit = !userData.isPremium &&
          userData.booksCount >= AppConstants.freeUserBookLimit;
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
      return;
    }
    widget.navigationShell.goBranch(navIndex, initialLocation: true);
  }

  void _onMessagesFromAppBar() {
    widget.navigationShell.goBranch(2, initialLocation: true);
  }

  static const double _homeLogoTopInset = 38;
  static const double _homeAppBarAfterLogo = 12;

  PreferredSizeWidget _buildHomeAppBar(
    BuildContext context,
    AppStrings t,
    ThemeData theme,
  ) {
    final topPad = MediaQuery.paddingOf(context).top;
    const rowHeight = 56.0;
    final barHeight =
        topPad + _homeLogoTopInset + rowHeight + _homeAppBarAfterLogo;

    return PreferredSize(
      preferredSize: Size.fromHeight(barHeight),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.only(
            top: topPad + _homeLogoTopInset,
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            bottom: _homeAppBarAfterLogo,
          ),
          child: SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: AppBrandLogo(semanticsLabel: t.appTitle),
                  ),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final unread = ref.watch(unreadNotificationsCountProvider);
                    return IconButton(
                      icon: NavIconWithUnreadIndicator(
                        badgeCount: unread,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      onPressed: () =>
                          context.push(AppRoutes.notifications),
                      tooltip: t.notifications,
                    );
                  },
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final chatUnread =
                        ref.watch(totalUnreadCountProvider);
                    final notifUnread =
                        ref.watch(unreadMessageNotificationCountProvider);
                    final total = chatUnread + notifUnread;
                    return IconButton(
                      icon: NavIconWithUnreadIndicator(
                        badgeCount: total,
                        child: const Icon(Icons.chat_bubble_outline),
                      ),
                      onPressed: _onMessagesFromAppBar,
                      tooltip: t.messages,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Clubs, Requests, Profile: 38px below status bar (same as home), 26px bold title, start-aligned.
  PreferredSizeWidget _buildSectionTitleAppBar(
    BuildContext context,
    ThemeData theme,
    String title, {
    Widget? trailing,
  }) {
    final topPad = MediaQuery.paddingOf(context).top;
    final titleStyle = theme.textTheme.titleLarge?.copyWith(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: theme.colorScheme.onSurface,
      height: 1.2,
    );
    const rowHeight = 48.0;
    final barHeight =
        topPad + _homeLogoTopInset + rowHeight + _homeAppBarAfterLogo;

    return PreferredSize(
      preferredSize: Size.fromHeight(barHeight),
      child: Material(
        color: theme.colorScheme.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.only(
            top: topPad + _homeLogoTopInset,
            left: AppSpacing.screenHorizontal,
            right: AppSpacing.screenHorizontal,
            bottom: _homeAppBarAfterLogo,
          ),
          child: SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.start,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _onCreateClubFromAppBar(BuildContext context) {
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

  Widget _buildClubsCreateTrailing(
    BuildContext context,
    ThemeData theme,
    AppStrings t,
  ) {
    const color = AppTheme.clubsCreateActionColor;
    return Tooltip(
      message: t.createClubAppBar,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onCreateClubFromAppBar(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.add_rounded, size: 22, color: color),
                const SizedBox(width: 4),
                Text(
                  t.createClubAppBar,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final t = AppStrings.get(locale);
    final theme = Theme.of(context);
    final userData = ref.watch(currentUserDataProvider).valueOrNull;
    final trialService = ref.read(premiumTrialServiceProvider);

    if (userData != null && !_notificationServiceInitialized) {
      _notificationServiceInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(notificationServiceProvider)
            .initialize(userData.uid);
      });
    }

    if (userData != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (_checkingTrialState || !mounted) return;
        _checkingTrialState = true;
        try {
          await trialService.handleTrialExpiryIfNeeded(userData);
          final refreshed = ref.read(currentUserDataProvider).valueOrNull;
          if (refreshed != null &&
              refreshed.trialEnded &&
              !_shownTrialEndedModal &&
              mounted) {
            _shownTrialEndedModal = true;
            final usage = await trialService.getTrialUsage(refreshed.uid);
            if (mounted) {
              await showTrialEndedModal(context, ref, usage: usage);
            }
          }
        } finally {
          _checkingTrialState = false;
        }
      });
    }

    final titles = [t.appTitle, t.navTabClubs, t.messages, t.requests, t.navTabProfile];
    final subtitle = _currentBranchIndex < titles.length
        ? titles[_currentBranchIndex]
        : t.appTitle;

    // Use [uri.path] for chrome: on StatefulShellRoute, [matchedLocation] can stay the
    // branch root (e.g. /clubs) while a child route (e.g. /club/:id) is visible.
    final locationPath = widget.state.uri.path;

    final PreferredSizeWidget? appBar;
    switch (_currentBranchIndex) {
      case 0:
        // Only the swap feed uses the shell header; book detail has its own AppBar.
        appBar = locationPath == AppRoutes.home
            ? _buildHomeAppBar(context, t, theme)
            : null;
      case 1:
        // Only the clubs list uses the shell title; detail/create/etc. use their own AppBar.
        if (locationPath == AppRoutes.clubs) {
          appBar = _buildSectionTitleAppBar(
            context,
            theme,
            subtitle,
            trailing: _buildClubsCreateTrailing(context, theme, t),
          );
        } else {
          appBar = null;
        }
      case 2:
        appBar = locationPath == AppRoutes.conversations
            ? buildDetailScreenAppBar(
                context,
                title: subtitle,
                onBackPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.home);
                  }
                },
              )
            : null;
      case 3:
        appBar = locationPath == AppRoutes.requests
            ? _buildSectionTitleAppBar(
                context,
                theme,
                subtitle,
                trailing: IconButton(
                  onPressed: () => context.push(AppRoutes.requestsHistory),
                  tooltip: t.history,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: SvgPicture.asset(
                    NavBarAssets.history,
                    width: 24,
                    height: 24,
                    colorFilter: ColorFilter.mode(
                      theme.colorScheme.onSurface,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              )
            : null;
      case 4:
        appBar = locationPath == AppRoutes.profile
            ? _buildSectionTitleAppBar(
                context,
                theme,
                subtitle,
                trailing: IconButton(
                  icon: const Icon(Icons.more_horiz),
                  tooltip: t.profileMenuTitle,
                  onPressed: () => context.push(AppRoutes.profileMenu),
                ),
              )
            : null;
      default:
        appBar = null;
    }

    return MainShellScope(
      inShell: true,
      child: Scaffold(
        appBar: appBar,
        body: Stack(
          children: [
            // Ensure branch content gets full body constraints (otherwise Column + Expanded can collapse).
            SizedBox.expand(child: widget.navigationShell),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: OfflineBanner(),
            ),
            if (userData?.isTrial == true && userData?.premiumExpiresAt != null)
              Positioned(
                top: 38,
                left: 12,
                right: 12,
                child: _TrialBanner(daysLeft: trialService.trialDaysRemaining(userData?.premiumExpiresAt)),
              ),
          ],
        ),
        bottomNavigationBar: Container(
          color: theme.colorScheme.surface,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(
                top: _BottomNavLayout.barPaddingTop,
                bottom: _BottomNavLayout.barPaddingBottom,
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _NavItem(
                      iconBuilder: (color) =>
                          _navBarSvg(NavBarAssets.home, color),
                      label: t.navTabHome,
                      selected: _isBottomNavSlotSelected(0),
                      onTap: () => _onTap(0),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final clubUnread =
                            ref.watch(unreadClubNotificationCountProvider);
                        return _NavItem(
                          iconBuilder: (color) =>
                              _navBarSvg(NavBarAssets.bookClubs, color),
                          label: t.navTabClubs,
                          selected: _isBottomNavSlotSelected(1),
                          onTap: () => _onTap(1),
                          showUnreadDot: clubUnread > 0,
                        );
                      },
                    ),
                    _FABNavItem(
                      icon: Icons.add,
                      tooltip: t.addBook,
                      onTap: () => _onTap(2),
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final pendingCount =
                            ref.watch(pendingReceivedCountProvider).valueOrNull ??
                                0;
                        final swapNotifUnread =
                            ref.watch(unreadSwapNotificationCountProvider);
                        return _NavItem(
                          iconBuilder: (color) =>
                              _navBarSvg(NavBarAssets.swap, color),
                          label: t.requests,
                          selected: _isBottomNavSlotSelected(3),
                          onTap: () => _onTap(3),
                          badgeCount: pendingCount > 0
                              ? pendingCount
                              : swapNotifUnread,
                          showUnreadDot: pendingCount > 0 &&
                              swapNotifUnread > 0,
                        );
                      },
                    ),
                    Consumer(
                      builder: (context, ref, _) {
                        final userData =
                            ref.watch(currentUserDataProvider).valueOrNull;
                        final photoUrl = userData?.photoUrl;
                        final selected = _isBottomNavSlotSelected(4);
                        return _NavItem(
                          iconBuilder: (color) => _ProfileNavAvatar(
                            photoUrl: photoUrl,
                            selected: selected,
                            color: color,
                          ),
                          label: t.navTabProfile,
                          selected: selected,
                          onTap: () => _onTap(4),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TrialBanner extends ConsumerWidget {
  const _TrialBanner({required this.daysLeft});

  final int daysLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppStrings.get(ref.watch(localeProvider));
    if (daysLeft > 5 || daysLeft <= 0) return const SizedBox.shrink();

    final text = daysLeft == 1
        ? t.trialEndsTomorrowBanner
        : t.trialEndsInDaysBanner(daysLeft);
    return Material(
      elevation: 1,
      borderRadius: BorderRadius.circular(10),
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.workspace_premium_outlined, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Sizes and spacing for the shell bottom navigation (icons, labels, insets).
abstract final class _BottomNavLayout {
  static const double barPaddingTop = 8;
  static const double barPaddingBottom = 8;
  static const double iconSize = 24;
  static const double iconSlotHeight = 28;
  static const double iconLabelGap = 5;
  static const double labelFontSize = 11;
}

typedef _NavIconBuilder = Widget Function(Color color);

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.iconBuilder,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
    this.showUnreadDot = false,
  });

  final _NavIconBuilder iconBuilder;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;
  final bool showUnreadDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    final iconWidget = SizedBox(
      height: _BottomNavLayout.iconSlotHeight,
      child: Center(child: iconBuilder(color)),
    );
    final iconWithBadge = NavIconWithUnreadIndicator(
      badgeCount: badgeCount,
      showDot: showUnreadDot,
      child: iconWidget,
    );

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            iconWithBadge,
            const SizedBox(height: _BottomNavLayout.iconLabelGap),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: _BottomNavLayout.labelFontSize,
                height: 1.15,
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _navBarSvg(String assetPath, Color color) {
  return SvgPicture.asset(
    assetPath,
    width: _BottomNavLayout.iconSize,
    height: _BottomNavLayout.iconSize,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    fit: BoxFit.contain,
  );
}

class _ProfileNavAvatar extends StatelessWidget {
  const _ProfileNavAvatar({
    required this.photoUrl,
    required this.selected,
    required this.color,
  });

  final String? photoUrl;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final borderW = selected ? 2.0 : 1.0;
    final borderColor = selected
        ? color
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.5);

    Widget fallback() => ColoredBox(
          color: theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            Icons.person_rounded,
            size: _BottomNavLayout.iconSize * 0.65,
            color: color,
          ),
        );

    return SizedBox(
      width: _BottomNavLayout.iconSlotHeight,
      height: _BottomNavLayout.iconSlotHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: borderColor, width: borderW),
        ),
        child: ClipOval(
          child: hasPhoto
              ? CachedNetworkImage(
                  imageUrl: photoUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                  errorWidget: (_, __, ___) => fallback(),
                )
              : fallback(),
        ),
      ),
    );
  }
}

class _FABNavItem extends StatelessWidget {
  const _FABNavItem({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: Center(
        child: Tooltip(
          message: tooltip,
          child: Material(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(16),
            elevation: 2,
            shadowColor: theme.colorScheme.primary.withValues(alpha: 0.4),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Icon(
                  icon,
                  color: theme.colorScheme.onPrimary,
                  size: _BottomNavLayout.iconSize + 4,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
