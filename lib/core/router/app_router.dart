// Port of src/routes/routes.tsx — the same public/protected split, expressed as
// a go_router redirect.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/presentation/screens/email_sent_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/reset_success_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/verify_otp_screen.dart';
import '../../features/auth/presentation/screens/verify_phone_number_screen.dart';
import '../../features/lobby/presentation/screens/dashboard_screen.dart';

abstract final class AppRoutes {
  const AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String resetSuccess = '/reset-success';
  static const String emailSent = '/email-sent';
  static const String verifyOtp = '/verify-otp';
  static const String verifyPhoneNumber = '/verify-phone-number';
  static const String dashboard = '/dashboard';

  /// Auth screens: reachable *only* without a session. A signed-in player
  /// landing here is bounced to the lobby.
  static const Set<String> public = {
    login,
    register,
    forgotPassword,
    resetPassword,
    resetSuccess,
    emailSent,
    verifyOtp,
    verifyPhoneNumber,
  };

  /// Reachable in either state. The lobby is the shop window — signed-out
  /// players browse it and convert from there, exactly as `/dashboard` sits
  /// outside both guards in the web app's routes.tsx.
  static const Set<String> open = {dashboard};
}

final routerProvider = Provider<GoRouter>((ref) {
  // Rebuild the redirect whenever auth status flips (sign-in, 401, 403).
  final notifier = ValueNotifier(0);
  ref.listen(
    authControllerProvider.select((s) => s.status),
    (_, __) => notifier.value++,
  );
  ref.onDispose(notifier.dispose);

  return GoRouter(
    // Web redirects "/" to the lobby; the app opens straight there. Signed-out
    // players land on the shop window rather than a login wall.
    initialLocation: AppRoutes.dashboard,
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final path = state.matchedLocation;

      // Still reading the Keychain — hold on the splash rather than flashing
      // the login screen at a signed-in player.
      if (auth.status == AuthStatus.unknown) return null;

      // Open to everyone — no redirect either way.
      if (AppRoutes.open.contains(path)) return null;

      final isPublic = AppRoutes.public.contains(path);

      if (!auth.isAuthenticated && !isPublic) return AppRoutes.login;

      // Signed-in players have no business on the auth screens.
      if (auth.isAuthenticated && isPublic) return AppRoutes.dashboard;

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, state) => SignupScreen(
          referralCode: state.uri.queryParameters['ref'],
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        // Opened from the emailed deep link, which carries ?token=…
        builder: (_, state) => ResetPasswordScreen(
          token: state.uri.queryParameters['token'],
        ),
      ),
      GoRoute(
        path: AppRoutes.resetSuccess,
        builder: (_, __) => const ResetSuccessScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailSent,
        builder: (_, state) => EmailSentScreen(
          type: state.uri.queryParameters['type'] ?? 'registration',
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyOtp,
        builder: (_, __) => const VerifyOtpScreen(),
      ),
      GoRoute(
        path: AppRoutes.verifyPhoneNumber,
        builder: (_, __) => const VerifyPhoneNumberScreen(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, __) => const DashboardScreen(),
      ),
    ],
  );
});
