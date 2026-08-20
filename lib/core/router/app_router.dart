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
import '../../features/account/presentation/screens/account_details_screen.dart';
import '../../features/account/presentation/screens/placeholder_screen.dart';
import '../../features/wallet/presentation/screens/account_history_screen.dart';
import '../../features/game/presentation/screens/game_play_screen.dart';
import '../../features/wallet/presentation/screens/buy_coins_screen.dart';
import '../../features/wallet/presentation/screens/payin_screen.dart';
import '../../features/wallet/presentation/screens/redeem_screen.dart';
import '../../features/lobby/presentation/screens/dashboard_screen.dart';
import '../../features/lobby/presentation/screens/games_screen.dart';
import '../../features/support/presentation/screens/support_screen.dart';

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

  // ── Side-panel destinations ────────────────────────────────────────────────
  static const String games = '/games';
  static const String favourites = '/favourites';
  static const String jackpot = '/jackpot';
  static const String accountHistory = '/account-history';
  static const String accountDetails = '/account-details';
  static const String activityReminder = '/activity-reminder';
  static const String gameplayLimits = '/gameplay-limits';
  static const String accessRestrictions = '/access-restrictions';
  static const String gameplayHistory = '/gameplay-history';
  static const String pushNotifications = '/push-notifications';
  static const String requestPostalCode = '/request-postal-code';
  static const String buyCoins = '/buy-coins';
  static const String redeem = '/redeem';
  static const String support = '/support';
  static const String referral = '/referral';
  static const String gcLoyaltyBonus = '/gc-loyalty-bonus';
  static const String weeklySubscription = '/weekly-subscription';
  static const String rewardExtra = '/reward-extra';
  static const String payin = '/payin';
  static const String play = '/play';
  static const String orderComplete = '/order-complete';
  static const String payoutComplete = '/payout-complete';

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
  /// outside both guards in the web app's routes.tsx. `/games` and `/support`
  /// join it: the catalogue is public (`/lobby/dashboard` needs no token) and
  /// support must be reachable by someone who cannot sign in.
  static const Set<String> open = {dashboard, games, support};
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
      GoRoute(
        path: AppRoutes.games,
        builder: (_, state) => GamesScreen(
          provider: state.uri.queryParameters['provider'],
        ),
      ),

      // Help Center. Web serves all three states from /support with optional
      // :topicId/:articleId segments; the nesting keeps the back stack right.
      GoRoute(
        path: AppRoutes.support,
        builder: (_, state) => SupportScreen(
          openForm: state.uri.queryParameters['form'] == 'open',
        ),
        routes: [
          GoRoute(
            path: ':topicId',
            builder: (_, state) => SupportTopicScreen(
              topicId: state.pathParameters['topicId']!,
            ),
            routes: [
              GoRoute(
                path: ':articleId',
                builder: (_, state) => SupportArticleScreen(
                  topicId: state.pathParameters['topicId']!,
                  articleId: state.pathParameters['articleId']!,
                ),
              ),
            ],
          ),
        ],
      ),

      GoRoute(
        path: AppRoutes.buyCoins,
        builder: (_, __) => const BuyCoinsScreen(),
      ),
      // /play/:gameId?provider=&currency=&name=
      GoRoute(
        path: '${AppRoutes.play}/:gameId',
        builder: (_, state) => GamePlayScreen(
          gameId: state.pathParameters['gameId']!,
          provider: state.uri.queryParameters['provider'],
          currency: state.uri.queryParameters['currency'],
          name: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        path: AppRoutes.payin,
        builder: (_, state) => PayInScreen(
          amount: state.uri.queryParameters['amount'],
          gc: state.uri.queryParameters['gc'],
          sc: state.uri.queryParameters['sc'],
          description: state.uri.queryParameters['description'],
        ),
      ),
      GoRoute(
        path: AppRoutes.redeem,
        builder: (_, state) => RedeemScreen(
          amount: state.uri.queryParameters['amount'],
        ),
      ),
      GoRoute(
        path: AppRoutes.accountDetails,
        builder: (_, __) => const AccountDetailsScreen(),
      ),
      // /account-history[/:tab] — the tab lives in the path, as on the web.
      GoRoute(
        path: AppRoutes.accountHistory,
        builder: (_, __) => const AccountHistoryScreen(),
        routes: [
          GoRoute(
            path: ':tab',
            builder: (_, state) => AccountHistoryScreen(
              tab: state.pathParameters['tab'],
            ),
          ),
        ],
      ),

      // Side-panel destinations. The web pages behind these have not been
      // ported yet; each resolves to a named scaffold so the menu navigates
      // end to end instead of dead-ending. See README "Not yet ported".
      ..._placeholders,
    ],
  );
});

/// Route → (title, blurb) for the unported screens.
const _placeholderRoutes = <String, (String, String, IconData)>{
  AppRoutes.favourites: (
    'Favourite',
    'Games you have starred will collect here.',
    Icons.favorite_border,
  ),
  AppRoutes.jackpot: (
    'Jackpot',
    'Jackpot games need a jackpot tag on the catalogue first.',
    Icons.emoji_events_outlined,
  ),
  AppRoutes.activityReminder: (
    'Activity Reminder',
    'Set a reminder that tells you how long you have been playing.',
    Icons.alarm,
  ),
  AppRoutes.gameplayLimits: (
    'Gameplay Limits',
    'Daily, weekly and monthly limits on play and purchases.',
    Icons.speed,
  ),
  AppRoutes.accessRestrictions: (
    'Access Restrictions',
    'Take a break or self-exclude from gameplay.',
    Icons.lock_outline,
  ),
  AppRoutes.gameplayHistory: (
    'Gameplay History',
    'Every round you have played, with stakes and outcomes.',
    Icons.history,
  ),
  AppRoutes.pushNotifications: (
    'Push Notifications',
    'Choose which alerts reach your device.',
    Icons.notifications_none,
  ),
  AppRoutes.requestPostalCode: (
    'Request Postal Code',
    'Request a free postal entry code by mail.',
    Icons.mail_outline,
  ),
  AppRoutes.referral: (
    'Refer a Friend',
    'Share your referral link and earn when friends play.',
    Icons.group_add_outlined,
  ),
  AppRoutes.gcLoyaltyBonus: (
    'GC Loyalty Bonus',
    'Loyalty rewards that grow with how much you play.',
    Icons.workspace_premium_outlined,
  ),
  AppRoutes.weeklySubscription: (
    'Weekly Subscription',
    'A weekly coin drop for subscribers.',
    Icons.calendar_month_outlined,
  ),
  AppRoutes.rewardExtra: (
    'Daily Missions',
    'Complete missions to earn extra rewards.',
    Icons.military_tech_outlined,
  ),
  AppRoutes.orderComplete: (
    'Order Complete',
    'Confirmation after a coin purchase.',
    Icons.check_circle_outline,
  ),
  AppRoutes.payoutComplete: (
    'Payout Complete',
    'Confirmation after a prize redemption.',
    Icons.savings_outlined,
  ),
};

List<GoRoute> get _placeholders => [
      for (final entry in _placeholderRoutes.entries)
        GoRoute(
          path: entry.key,
          builder: (_, __) => PlaceholderScreen(
            title: entry.value.$1,
            description: entry.value.$2,
            icon: entry.value.$3,
          ),
        ),
    ];
