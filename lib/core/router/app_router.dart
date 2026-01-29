import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/features/auth/presentation/screens/login_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/signup_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/home_screen.dart';
import 'package:ketabna/features/auth/presentation/screens/signup_success_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/signup-success',
        builder: (context, state) => const SignupSuccessScreen(),
      ),
    ],
  );
}
