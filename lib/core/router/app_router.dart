import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/core/router/auth_refresh_notifier.dart';
import 'package:ketabna/features/auth/presentation/screens/login_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/signup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_screen.dart';

final authRefreshNotifierProvider =
    ChangeNotifierProvider<AuthRefreshNotifier>((ref) => AuthRefreshNotifier());

final goRouterProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(authRefreshNotifierProvider);
  return GoRouter(
    initialLocation: AppRoutes.login,
    refreshListenable: notifier,
    redirect: (BuildContext context, GoRouterState state) {
      if (notifier.isLoading) return null;
      final user = notifier.currentUser;
      final isPublicRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.signup ||
          state.matchedLocation == AppRoutes.resetPassword;
      final isOnboardingRoute = state.matchedLocation == AppRoutes.onboarding;
      final onboardingComplete = notifier.isOnboardingComplete;

      if (user == null) {
        return isPublicRoute ? null : AppRoutes.login;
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
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => const ResetPasswordScreen(),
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
    ],
  );
});

