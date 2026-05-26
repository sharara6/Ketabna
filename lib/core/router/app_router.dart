import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/router/auth_refresh_notifier.dart';
import 'package:ketabna/core/theme/app_spacing.dart';
import 'package:ketabna/core/widgets/main_shell_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_menu_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/phone_verification_screen.dart';
import 'package:ketabna/features/books/presentation/screens/add_book_screen.dart';
import 'package:ketabna/features/books/presentation/screens/book_detail_screen.dart';
import 'package:ketabna/features/books/presentation/screens/edit_book_screen.dart';
import 'package:ketabna/features/books/presentation/screens/my_books_screen.dart';
import 'package:ketabna/features/books/domain/models/book_model.dart';
import 'package:ketabna/features/clubs/presentation/screens/clubs_list_screen.dart';
import 'package:ketabna/features/clubs/presentation/screens/club_detail_screen.dart';
import 'package:ketabna/features/clubs/presentation/screens/create_club_screen.dart';
import 'package:ketabna/features/clubs/presentation/screens/discussion_thread_screen.dart';
import 'package:ketabna/features/clubs/presentation/screens/my_clubs_screen.dart';
import 'package:ketabna/features/messaging/presentation/screens/conversations_list_screen.dart';
import 'package:ketabna/features/messaging/presentation/screens/chat_screen.dart';
import 'package:ketabna/features/swap_requests/presentation/screens/requests_screen.dart';
import 'package:ketabna/features/swap_requests/presentation/screens/swap_request_detail_screen.dart';
import 'package:ketabna/features/moderation/presentation/screens/blocked_users_screen.dart';

final authRefreshNotifierProvider =
    ChangeNotifierProvider<AuthRefreshNotifier>((ref) => AuthRefreshNotifier());

/// Shared page transition: smooth fade + slide up
CustomTransitionPage<void> _buildPage(Widget child, GoRouterState state) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: AppSpacing.durationMedium,
    reverseTransitionDuration: AppSpacing.durationFast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(
        parent: animation,
        curve: AppSpacing.curveEnter,
        reverseCurve: AppSpacing.curveExit,
      );
      return FadeTransition(
        opacity: curve,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curve),
          child: child,
        ),
      );
    },
  );
}

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(authRefreshNotifierProvider);
  return GoRouter(
    initialLocation: AppRoutes.root,
    refreshListenable: notifier,
    redirect: (BuildContext context, GoRouterState state) {
      if (notifier.isLoading) return null;
      final user = notifier.currentUser;
      final location = state.matchedLocation;
      final isPublicRoute = location == AppRoutes.login ||
          location == AppRoutes.phoneVerification ||
          location == AppRoutes.root;
      final isOnboardingRoute = location == AppRoutes.onboarding;
      final onboardingComplete = notifier.isOnboardingComplete;

      if (user == null) {
        if (location.startsWith('${AppRoutes.clubDetailPath}/')) {
          notifier.setPendingRoute(location);
        }
        if (isPublicRoute) return null;
        return AppRoutes.phoneVerification;
      }
      if (onboardingComplete == true) {
        final pending = notifier.takePendingRoute();
        if (pending != null) return pending;
        if (isPublicRoute) return AppRoutes.home;
        if (isOnboardingRoute) return AppRoutes.home;
        return null;
      }
      if (onboardingComplete == false) {
        if (isPublicRoute) return AppRoutes.onboarding;
        if (location == AppRoutes.home ||
            location.startsWith(AppRoutes.home) ||
            location.startsWith(AppRoutes.bookDetailPath) ||
            location == AppRoutes.clubs ||
            location.startsWith(AppRoutes.clubDetailPath) ||
            location == AppRoutes.conversations ||
            location.startsWith(AppRoutes.chatPath) ||
            location == AppRoutes.requests ||
            location == AppRoutes.requestsHistory ||
            location.startsWith('${AppRoutes.swapRequestDetailPath}/') ||
            location == AppRoutes.profile ||
            location == AppRoutes.profileMenu ||
            location == AppRoutes.blockedUsers) {
          return AppRoutes.onboarding;
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.root,
        pageBuilder: (context, state) =>
            _buildPage(const PhoneVerificationScreen(), state),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _buildPage(const PhoneVerificationScreen(), state),
      ),
      GoRoute(
        path: AppRoutes.phoneVerification,
        pageBuilder: (context, state) =>
            _buildPage(const PhoneVerificationScreen(), state),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _buildPage(const OnboardingScreen(), state),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        pageBuilder: (context, state) =>
            _buildPage(const ProfileSetupScreen(), state),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShellScreen(
          state: state,
          navigationShell: navigationShell,
        ),
        branches: [
          // Branch 0: Home (Swap Feed). Book detail is a root sibling route so it is not
          // stacked twice in this branch (duplicate Page keys when opening from My Books).
          StatefulShellBranch(
            initialLocation: AppRoutes.home,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    _buildPage(const HomeScreen(), state),
              ),
            ],
          ),
          // Branch 1: Clubs + Club detail, Create club, My clubs, Discussion
          StatefulShellBranch(
            initialLocation: AppRoutes.clubs,
            routes: [
              GoRoute(
                path: AppRoutes.clubs,
                pageBuilder: (context, state) =>
                    _buildPage(const ClubsListScreen(), state),
              ),
              GoRoute(
                path: '${AppRoutes.clubDetailPath}/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return _buildPage(ClubDetailScreen(clubId: id), state);
                },
              ),
              GoRoute(
                path: AppRoutes.createClub,
                pageBuilder: (context, state) =>
                    _buildPage(const CreateClubScreen(), state),
              ),
              GoRoute(
                path: AppRoutes.myClubs,
                pageBuilder: (context, state) =>
                    _buildPage(const MyClubsScreen(), state),
              ),
              GoRoute(
                path: '${AppRoutes.discussionThreadPath}/:clubId/:discussionId',
                pageBuilder: (context, state) {
                  final clubId = state.pathParameters['clubId'] ?? '';
                  final discussionId =
                      state.pathParameters['discussionId'] ?? '';
                  return _buildPage(
                    DiscussionThreadScreen(
                        clubId: clubId, discussionId: discussionId),
                    state,
                  );
                },
              ),
            ],
          ),
          // Branch 2: Messages + Chat
          StatefulShellBranch(
            initialLocation: AppRoutes.conversations,
            routes: [
              GoRoute(
                path: AppRoutes.conversations,
                pageBuilder: (context, state) =>
                    _buildPage(const ConversationsListScreen(), state),
              ),
              GoRoute(
                path: '${AppRoutes.chatPath}/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return _buildPage(ChatScreen(conversationId: id), state);
                },
              ),
            ],
          ),
          // Branch 3: Requests (Received / Sent) + history sub-route
          StatefulShellBranch(
            initialLocation: AppRoutes.requests,
            routes: [
              GoRoute(
                path: AppRoutes.requests,
                pageBuilder: (context, state) =>
                    _buildPage(const RequestsScreen(), state),
              ),
              GoRoute(
                path: AppRoutes.requestsHistory,
                pageBuilder: (context, state) =>
                    _buildPage(const RequestsHistoryScreen(), state),
              ),
              GoRoute(
                path: '${AppRoutes.swapRequestDetailPath}/:requestId',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['requestId'] ?? '';
                  return _buildPage(SwapRequestDetailScreen(requestId: id), state);
                },
              ),
            ],
          ),
          // Branch 4: Profile + profile menu
          StatefulShellBranch(
            initialLocation: AppRoutes.profile,
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                pageBuilder: (context, state) =>
                    _buildPage(const ProfileScreen(), state),
              ),
              GoRoute(
                path: AppRoutes.profileMenu,
                pageBuilder: (context, state) =>
                    _buildPage(const ProfileMenuScreen(), state),
              ),
              GoRoute(
                path: AppRoutes.blockedUsers,
                pageBuilder: (context, state) =>
                    _buildPage(const BlockedUsersScreen(), state),
              ),
            ],
          ),
        ],
      ),
      // Pushed on top of shell (full-screen)
      GoRoute(
        path: AppRoutes.addBook,
        pageBuilder: (context, state) =>
            _buildPage(const AddBookScreen(), state),
      ),
      GoRoute(
        path: AppRoutes.myBooks,
        pageBuilder: (context, state) =>
            _buildPage(const MyBooksScreen(), state),
      ),
      GoRoute(
        path: '${AppRoutes.bookDetailPath}/:id',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return _buildPage(BookDetailScreen(bookId: id), state);
        },
      ),
      GoRoute(
        path: '${AppRoutes.editBookPath}/:id',
        pageBuilder: (context, state) {
          final book = state.extra as BookModel;
          return _buildPage(EditBookScreen(book: book), state);
        },
      ),
    ],
  );
});
