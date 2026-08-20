// Port of useLobbyGames.playGame.
//
// Guests are sent to sign in; everyone else lands on /play/:launchId carrying
// the provider, the selected play currency and the title.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/lobby_models.dart';
import 'coin_provider.dart';

void playGame(BuildContext context, WidgetRef ref, LobbyGame game) {
  if (!ref.read(authControllerProvider).isAuthenticated) {
    context.go(AppRoutes.login);
    return;
  }

  final currency = ref.read(selectedCoinProvider).currency;
  final id = Uri.encodeComponent(game.launchId);
  final name = Uri.encodeComponent(game.name);

  context.go(
    '${AppRoutes.play}/$id'
    '?provider=${game.provider}&currency=$currency&name=$name',
  );
}
