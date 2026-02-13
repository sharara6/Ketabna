import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/router/auth_refresh_notifier.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_setup_screen.dart';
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

final authRefreshNotifierProvider =
    ChangeNotifierProvider<AuthRefreshNotifier>((ref) => AuthRefreshNotifier());

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(authRefreshNotifierProvider);
  return GoRouter(
    initialLocation: AppRoutes.root, // Open to sign up (root shows PhoneVerificationScreen)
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

      // Not logged in: always show sign up (phone verification), never onboarding
      if (user == null) {
        if (isPublicRoute) return null; // already on root/login/phone-verification
        return AppRoutes.phoneVerification;
      }
      // Logged in and onboarding done → home (and leave public/onboarding)
      if (onboardingComplete == true) {
        if (isPublicRoute) return AppRoutes.home;
        if (isOnboardingRoute) return AppRoutes.home;
        return null;
      }
      // Logged in but onboarding not done: only redirect when we know it's incomplete.
      // When onboardingComplete is null we're still loading user data — don't send to onboarding yet.
      if (onboardingComplete == false) {
        if (isPublicRoute) return AppRoutes.onboarding;
        if (state.matchedLocation == AppRoutes.home) return AppRoutes.onboarding;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (context, state) => const PhoneVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const PhoneVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.phoneVerification,
        builder: (context, state) => const PhoneVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.addBook,
        builder: (context, state) => const AddBookScreen(),
      ),
      GoRoute(
        path: AppRoutes.myBooks,
        builder: (context, state) => const MyBooksScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.bookDetailPath}/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return BookDetailScreen(bookId: id);
        },
      ),
      GoRoute(
        path: '${AppRoutes.editBookPath}/:id',
        builder: (context, state) {
          final book = state.extra as BookModel;
          return EditBookScreen(book: book);
        },
      ),
      GoRoute(
        path: AppRoutes.clubs,
        builder: (context, state) => const ClubsListScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.clubDetailPath}/:id',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ClubDetailScreen(clubId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.createClub,
        builder: (context, state) => const CreateClubScreen(),
      ),
      GoRoute(
        path: AppRoutes.myClubs,
        builder: (context, state) => const MyClubsScreen(),
      ),
      GoRoute(
        path: '${AppRoutes.discussionThreadPath}/:clubId/:discussionId',
        builder: (context, state) {
          final clubId = state.pathParameters['clubId'] ?? '';
          final discussionId = state.pathParameters['discussionId'] ?? '';
          return DiscussionThreadScreen(
            clubId: clubId,
            discussionId: discussionId,
          );
        },
      ),
    ],
  );
});
