import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zuwa_casino_app/app.dart';
import 'package:zuwa_casino_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:zuwa_casino_app/features/lobby/data/lobby_models.dart';
import 'package:zuwa_casino_app/features/lobby/data/wallet_models.dart';
import 'package:zuwa_casino_app/features/lobby/presentation/providers/lobby_providers.dart';

/// Pins the session so boot does not touch secure storage.
class _UnauthenticatedAuth extends AuthController {
  @override
  AuthState build() => const AuthState(status: AuthStatus.unauthenticated);
}

void main() {
  testWidgets('app boots into a MaterialApp', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        // The app now opens on the lobby, which fetches rails and balances.
        // Stub both so the boot test stays offline and leaves no pending
        // timers behind.
        overrides: [
          authControllerProvider.overrideWith(_UnauthenticatedAuth.new),
          lobbySectionsProvider.overrideWith((ref) async => LobbySections.empty),
          walletBalanceProvider.overrideWith((ref) async => WalletBalance.zero),
        ],
        child: const ZuwaCasinoApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
