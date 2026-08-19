import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zuwa_casino_app/core/router/app_router.dart';
import 'package:zuwa_casino_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:zuwa_casino_app/features/lobby/data/coin_package.dart';
import 'package:zuwa_casino_app/features/lobby/data/lobby_models.dart';
import 'package:zuwa_casino_app/features/lobby/data/wallet_models.dart';
import 'package:zuwa_casino_app/features/lobby/presentation/providers/lobby_providers.dart';
import 'package:zuwa_casino_app/features/promos/data/promo_prefs.dart';
import 'package:zuwa_casino_app/features/promos/presentation/providers/promo_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuwa_casino_app/features/lobby/presentation/screens/dashboard_screen.dart';

/// Stands in for the real controller so a test can pin the session state
/// without touching secure storage or the network.
class _FakeAuth extends AuthController {
  _FakeAuth(this._initial);

  final AuthState _initial;

  @override
  AuthState build() => _initial;
}

LobbyGame _game(String name) => LobbyGame(
      key: 'revolver:$name',
      launchId: name,
      name: name,
      image: '', // no network fetch in tests; the card falls back to the title
      provider: 'revolver',
      vendor: 'Revolver Gaming',
    );

final _sections = LobbySections(
  featuredGames: [_game('Multiplier Man'), _game('Good Fishes')],
  hottestGames: [_game('Parrots of Caribbean')],
  newReleases: [_game('Sky High')],
  topGames: [_game('Touchdown Blitz')],
  bestOfHappyMe: [_game('Lucky Mega Wheel')],
  allGames: [_game('Fortune Glance')],
);

const _packages = [
  CoinPackage(
    id: 'pkg-1',
    name: 'Special Discount',
    goldCoins: 324000,
    freeSc: 18,
    priceUsd: 11.99,
    originalPriceUsd: 14.99,
    onSale: true,
    badgeLabel: 'Special Discount',
    isFeatured: true,
  ),
];

Future<void> _pumpLobby(
  WidgetTester tester, {
  required bool signedIn,
  // The lobby list is lazy, so a section only exists once it is near the
  // viewport. Tests that assert on the lower blocks ask for a taller one.
  double height = 1600,
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = Size(420, height);
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      GoRoute(
        path: AppRoutes.dashboard,
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(path: AppRoutes.login, builder: (_, __) => const SizedBox()),
      GoRoute(path: AppRoutes.register, builder: (_, __) => const SizedBox()),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(
          () => _FakeAuth(
            AuthState(
              status: signedIn
                  ? AuthStatus.authenticated
                  : AuthStatus.unauthenticated,
            ),
          ),
        ),
        lobbySectionsProvider.overrideWith((ref) async => _sections),
        walletBalanceProvider.overrideWith(
          (ref) async => const WalletBalance(gold: '270000.00', sweep: '4.20'),
        ),
        quickBuyProvider.overrideWith((ref) async => _packages),
        // The lobby mounts PromoChain, which reads these flags.
        promoPrefsProvider.overrideWithValue(_prefs),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pump(); // resolve the stubbed futures
  await tester.pump();
}

late PromoPrefs _prefs;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _prefs = PromoPrefs(await SharedPreferences.getInstance());
  });

  group('dashboard forks on session', () {
    testWidgets('signed out shows the marketing page', (tester) async {
      await _pumpLobby(tester, signedIn: false);

      // Header sells the account.
      expect(find.text('Log In'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);

      // Nothing account-specific leaks to a browsing visitor.
      expect(find.textContaining('GC 270000'), findsNothing);
      expect(find.text('Get Coins'), findsNothing);

      // Marketing sections, in Dashboard.tsx's order.
      expect(find.text('Claim Welcome Offer'), findsWidgets);
      expect(find.text('Featured Games'), findsOneWidget);

      // The signed-in lobby's rails must not appear here.
      expect(find.text('Continue Playing'), findsNothing);
      expect(find.text('Hottest Game Right Now'), findsNothing);
    });

    testWidgets('marketing page carries every numbered section', (tester) async {
      await _pumpLobby(tester, signedIn: false, height: 6000);

      // 2 → 8 in Dashboard.tsx. (5, "Real Wins", is disabled in the web.)
      expect(find.text('Featured Games'), findsOneWidget);
      expect(find.text('Browse All Games'), findsOneWidget);
      expect(find.text('More generous\nevery single day'), findsOneWidget);
      expect(find.text('Built different on purpose'), findsOneWidget);
      expect(find.text('Ready to Win?'), findsOneWidget);
      expect(find.text('Create Your Free Account.'), findsOneWidget);
      expect(find.text("Sign Up – It's Free!!"), findsOneWidget);
      expect(find.text('Frequently Asked Questions'), findsOneWidget);
      expect(find.text('Still got question?'), findsOneWidget);
      expect(find.text('Help Center'), findsOneWidget);

      // Section 8 is the shared SiteFooter, not a bespoke stub.
      expect(find.text('LEGAL'), findsOneWidget);
      expect(find.text('SOCIALS'), findsOneWidget);
    });

    testWidgets('FAQ opens the first item and allows only one open',
        (tester) async {
      await _pumpLobby(tester, signedIn: false, height: 6000);

      const first = 'Gold Coins (GC) are free virtual coins';
      const second = 'Sweeps Coins (SC) can be redeemed for real prizes';

      // First panel starts open, as `useState(0)` does on the web.
      expect(find.textContaining(first), findsOneWidget);
      expect(find.textContaining(second), findsNothing);

      await tester.tap(find.text('Can I win real money?'));
      await tester.pumpAndSettle();

      // Opening the second closes the first.
      expect(find.textContaining(second), findsOneWidget);
      expect(find.textContaining(first), findsNothing);
    });

    testWidgets('signed in shows the game lobby', (tester) async {
      await _pumpLobby(tester, signedIn: true);

      // Wallet + account controls.
      expect(find.text('GC 270000.00'), findsOneWidget);
      expect(find.text('SC 4.20'), findsOneWidget);
      expect(find.text('Get Coins'), findsOneWidget);

      // Rails from /lobby/dashboard.
      expect(find.text('Hottest Game Right Now'), findsOneWidget);
      expect(find.text('New Releases'), findsOneWidget);

      // Marketing-only content is gone.
      expect(find.text('Log In'), findsNothing);
      expect(find.text('Built different on purpose'), findsNothing);
    });

    testWidgets('empty rails are dropped rather than left as bare headings',
        (tester) async {
      await _pumpLobby(tester, signedIn: true);

      // The stub leaves buyingFeatures/bestOfHappyMe/revolverGames empty, and
      // continuePlaying null.
      expect(find.text('Buying Features'), findsNothing);
      expect(find.text('Best of HappyMe'), findsNothing);
      expect(find.text('Continue Playing'), findsNothing);

      // Populated ones still render.
      expect(find.text('Top Games'), findsOneWidget);
    });

    testWidgets('signed-in lobby carries the non-rail blocks too',
        (tester) async {
      await _pumpLobby(tester, signedIn: true, height: 6000);

      // Section order and presence follows Lobby.tsx.
      expect(
        find.text('Complete Daily Missions and Earn Rewards'),
        findsOneWidget,
      );
      expect(find.text('Best of HappyMe'), findsOneWidget);
      expect(find.text('Jackpot Games'), findsOneWidget);

      // Quick Buy renders the package figures formatted as the web does.
      expect(find.text('Quick Buy'), findsOneWidget);
      expect(find.text('GC 324,000'), findsOneWidget);
      expect(find.text('\$11.99'), findsOneWidget);
      expect(find.text('\$14.99'), findsOneWidget); // struck-through original

      // Site footer columns.
      expect(find.text('LEGAL'), findsOneWidget);
      expect(find.text('SUPPORT'), findsOneWidget);
      expect(find.text('SOCIALS'), findsOneWidget);
    });
  });
}
