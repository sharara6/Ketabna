import 'package:flutter_test/flutter_test.dart';
import 'package:ketabna/core/router/app_routes.dart';

void main() {
  group('AppRoutes', () {
    test('all route paths are non-empty and start with /', () {
      expect(AppRoutes.login, isNotEmpty);
      expect(AppRoutes.login, startsWith('/'));
      expect(AppRoutes.signup, isNotEmpty);
      expect(AppRoutes.signup, startsWith('/'));
      expect(AppRoutes.resetPassword, isNotEmpty);
      expect(AppRoutes.resetPassword, startsWith('/'));
      expect(AppRoutes.home, isNotEmpty);
      expect(AppRoutes.home, startsWith('/'));
      expect(AppRoutes.onboarding, isNotEmpty);
      expect(AppRoutes.onboarding, startsWith('/'));
      expect(AppRoutes.profileSetup, isNotEmpty);
      expect(AppRoutes.profileSetup, startsWith('/'));
      expect(AppRoutes.profile, isNotEmpty);
      expect(AppRoutes.profile, startsWith('/'));
    });

    test('route paths have expected values for deep linking', () {
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.signup, '/signup');
      expect(AppRoutes.resetPassword, '/reset-password');
      expect(AppRoutes.home, '/home');
      expect(AppRoutes.onboarding, '/onboarding');
      expect(AppRoutes.profileSetup, '/profile-setup');
      expect(AppRoutes.profile, '/profile');
    });
  });
}
