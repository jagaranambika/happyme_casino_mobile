import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/promos/presentation/providers/promo_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // The app is dark-only and portrait-first, like the web lobby on mobile.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);

  // Promo gating flags are read synchronously by the popup chain, so resolve
  // SharedPreferences before the first frame rather than racing it.
  final promoPrefs = await loadPromoPrefs();

  runApp(
    ProviderScope(
      overrides: [promoPrefsProvider.overrideWithValue(promoPrefs)],
      child: const ZuwaCasinoApp(),
    ),
  );
}
