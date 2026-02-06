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

final authRefreshNotifierProvider =
    ChangeNotifierProvider<AuthRefreshNotifier>((ref) => AuthRefreshNotifier());

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(authRefreshNotifierProvider);
  return GoRouter(
    initialLocation: AppRoutes.phoneVerification,
    refreshListenable: notifier,
    redirect: (BuildContext context, GoRouterState state) {
      if (notifier.isLoading) return null;
      final user = notifier.currentUser;
      final isPublicRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.phoneVerification;
      final isOnboardingRoute = state.matchedLocation == AppRoutes.onboarding;
      final onboardingComplete = notifier.isOnboardingComplete;

      if (user == null) {
        // Send /login to phone screen so user lands on input directly
        if (state.matchedLocation == AppRoutes.login) {
          return AppRoutes.phoneVerification;
        }
        return isPublicRoute ? null : AppRoutes.phoneVerification;
      }
      // Logged in and onboarding done → home (and leave public/onboarding)
      if (onboardingComplete == true) {
        if (isPublicRoute) return AppRoutes.home;
        if (isOnboardingRoute) return AppRoutes.home;
        return null;
      }
      // Logged in but onboarding not done (or still loading) → onboarding
      if (isPublicRoute) return AppRoutes.onboarding;
      if (state.matchedLocation == AppRoutes.home) return AppRoutes.onboarding;
      return null;
    },
    routes: [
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
    ],
  );
});
