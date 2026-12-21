import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/settings_controller.dart';

class RustForgeApp extends ConsumerWidget {
  const RustForgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);

    return MaterialApp.router(
      title: 'RustForge Academy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(animationsEnabled: settings.animationsEnabled),
      darkTheme: AppTheme.dark(animationsEnabled: settings.animationsEnabled),
      themeMode: settings.themeMode,
      routerConfig: appRouter,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(settings.textScale),
            // Le réglage de l'app s'ajoute à celui du système : les widgets qui
            // lisent MediaQuery.disableAnimations (graphiques...) le respectent.
            disableAnimations:
                mediaQuery.disableAnimations || !settings.animationsEnabled,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
