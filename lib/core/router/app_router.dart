import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_routes.dart';
import 'package:ketabna/features/auth/presentation/screens/login_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/signup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_setup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/profile_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: AppRoutes.login,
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
}
