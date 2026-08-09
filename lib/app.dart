import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_providers.dart';

class ZuwaCasinoApp extends ConsumerStatefulWidget {
  const ZuwaCasinoApp({super.key});

  @override
  ConsumerState<ZuwaCasinoApp> createState() => _ZuwaCasinoAppState();
}

class _ZuwaCasinoAppState extends ConsumerState<ZuwaCasinoApp> {
  @override
  void initState() {
    super.initState();
    // Read the persisted token before the first frame settles so the router
    // can decide between /login and /dashboard without flashing either.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).restore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'HappyMe Casino',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
