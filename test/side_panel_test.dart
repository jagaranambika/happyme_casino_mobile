import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zuwa_casino_app/core/router/app_router.dart';
import 'package:zuwa_casino_app/features/auth/data/models/auth_models.dart';
import 'package:zuwa_casino_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:zuwa_casino_app/features/lobby/data/wallet_models.dart';
import 'package:zuwa_casino_app/features/lobby/presentation/providers/lobby_providers.dart';
import 'package:zuwa_casino_app/features/lobby/presentation/widgets/side_panel.dart';

class _FakeAuth extends AuthController {
  _FakeAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

Future<void> _openPanel(WidgetTester tester, {UserProfile? profile}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(420, 2400);
  addTearDown(tester.view.reset);

  final key = GlobalKey<ScaffoldState>();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuth(
            AuthState(status: AuthStatus.authenticated, profile: profile),
          ),
        ),
        walletBalanceProvider.overrideWith(
          (ref) async => const WalletBalance(gold: '270000.00', sweep: '4.20'),
        ),
      ],
      child: MaterialApp(
        home: Scaffold(key: key, endDrawer: const SidePanel()),
      ),
    ),
  );

  key.currentState!.openEndDrawer();
  await tester.pumpAndSettle();
}

void main() {
  group('SidePanel', () {
    testWidgets('greets by nickname and shows the copyable public id',
        (tester) async {
      await _openPanel(
        tester,
        profile: const UserProfile(
          raw: {},
          nickname: 'Ace',
          firstName: 'Jane',
          publicUserId: 'HM-12345',
        ),
      );

      expect(find.text('Hello, Ace'), findsOneWidget);
      expect(find.text('ID: HM-12345'), findsOneWidget);
    });

    testWidgets('falls back to first name when the nickname is blank',
        (tester) async {
      // Nickname comes back as an empty string for fresh accounts, which must
      // not produce "Hello, ".
      await _openPanel(
        tester,
        profile: const UserProfile(raw: {}, nickname: '', firstName: 'Jane'),
      );
      expect(find.text('Hello, Jane'), findsOneWidget);
    });

    testWidgets('falls back to "there" with no name at all', (tester) async {
      await _openPanel(tester, profile: const UserProfile(raw: {}));
      expect(find.text('Hello, there'), findsOneWidget);
    });

    testWidgets('renders every section and the wallet actions', (tester) async {
      await _openPanel(tester, profile: const UserProfile(raw: {}));

      for (final label in ['GAMES', 'GENERAL', 'RESOURCES']) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      for (final label in [
        'Home',
        'All Games',
        'Favourite',
        'Jackpot',
        'My Account',
        'Responsible Social Gameplay',
        'Gameplay',
        'Push Notifications',
        'Terms & Policy',
        'Contact Us',
        'FAQ',
        'Request Postal Code',
        'Logout',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }

      // Balances and the two wallet CTAs.
      expect(find.text('270000.00'), findsOneWidget);
      expect(find.text('4.20'), findsOneWidget);
      expect(find.text('Get Coins'), findsOneWidget);
      expect(find.text('Redeem'), findsOneWidget);
    });

    testWidgets('All Games starts expanded, other groups start collapsed',
        (tester) async {
      await _openPanel(tester, profile: const UserProfile(raw: {}));

      // defaultOpen on the web.
      expect(find.text('Revolver'), findsOneWidget);
      expect(find.text('Vegas'), findsOneWidget);

      // Collapsed until tapped.
      expect(find.text('Account History'), findsNothing);

      await tester.tap(find.text('My Account'));
      await tester.pumpAndSettle();

      expect(find.text('Account History'), findsOneWidget);
      expect(find.text('Account Details'), findsOneWidget);
    });
  });

  group('side-panel destinations', () {
    test('every route the panel links to is registered', () {
      // Guards against a menu entry pointing at a path with no GoRoute, which
      // would throw at tap time rather than at build time.
      const linked = [
        AppRoutes.dashboard,
        AppRoutes.games,
        AppRoutes.favourites,
        AppRoutes.jackpot,
        AppRoutes.accountHistory,
        AppRoutes.accountDetails,
        AppRoutes.activityReminder,
        AppRoutes.gameplayLimits,
        AppRoutes.accessRestrictions,
        AppRoutes.gameplayHistory,
        AppRoutes.pushNotifications,
        AppRoutes.requestPostalCode,
        AppRoutes.buyCoins,
        AppRoutes.redeem,
        AppRoutes.support,
        AppRoutes.login,
        // Footer + lobby destinations.
        AppRoutes.referral,
        AppRoutes.gcLoyaltyBonus,
        AppRoutes.weeklySubscription,
        AppRoutes.rewardExtra,
        AppRoutes.payin,
        AppRoutes.orderComplete,
        AppRoutes.payoutComplete,
      ];

      final container = ProviderContainer(
        overrides: [
          // Building the real controller would reach for secure storage.
          authControllerProvider.overrideWith(
            () => _FakeAuth(
              const AuthState(status: AuthStatus.unauthenticated),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      final router = container.read(routerProvider);
      addTearDown(router.dispose);

      final registered = router.configuration.routes
          .whereType<GoRoute>()
          .map((r) => r.path)
          .toSet();

      for (final path in linked) {
        expect(registered, contains(path), reason: path);
      }
    });
  });
}
