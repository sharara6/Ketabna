import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ketabna/core/router/app_router.dart';
import 'package:ketabna/core/router/app_routes.dart';

void main() {
  group('AppRouter', () {
    test('router has all expected routes registered', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final router = container.read(goRouterProvider);
      final routes = router.configuration.routes;
      final paths = routes.whereType<GoRoute>().map((r) => r.path).toList();
      expect(paths, contains(AppRoutes.login));
      expect(paths, contains(AppRoutes.signup));
      expect(paths, contains(AppRoutes.resetPassword));
      expect(paths, contains(AppRoutes.home));
      expect(paths, contains(AppRoutes.onboarding));
      expect(paths, contains(AppRoutes.profileSetup));
      expect(paths, contains(AppRoutes.profile));
    });
  });
}
