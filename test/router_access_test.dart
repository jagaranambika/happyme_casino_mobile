import 'package:flutter_test/flutter_test.dart';
import 'package:zuwa_casino_app/core/router/app_router.dart';

void main() {
  group('route categories', () {
    test('the lobby is open in both auth states', () {
      // Mirrors routes.tsx, where /dashboard sits outside PublicRoute and
      // ProtectedRoute alike. A regression here would either wall off the
      // lobby from browsing players or bounce signed-in ones away from it.
      expect(AppRoutes.open, contains(AppRoutes.dashboard));
      expect(AppRoutes.public, isNot(contains(AppRoutes.dashboard)));
    });

    test('auth screens stay signed-out only', () {
      for (final route in [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.forgotPassword,
        AppRoutes.verifyOtp,
        AppRoutes.verifyPhoneNumber,
      ]) {
        expect(AppRoutes.public, contains(route), reason: route);
        expect(AppRoutes.open, isNot(contains(route)), reason: route);
      }
    });

    test('open and public never overlap', () {
      expect(AppRoutes.open.intersection(AppRoutes.public), isEmpty);
    });
  });
}
