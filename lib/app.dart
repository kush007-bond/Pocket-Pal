import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/presentation/router/app_router.dart';
import 'package:pocket_pal/presentation/theme/app_theme.dart';

/// Main application widget.
class PocketPalApp extends ConsumerWidget {
  const PocketPalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Pocket Pal',
      debugShowCheckedModeBanner: false,

      // Theme configuration
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // TODO: Get from settings provider
      // Router configuration
      routerConfig: appRouter,
    );
  }
}
