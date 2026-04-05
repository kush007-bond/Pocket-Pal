import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:pocket_pal/app.dart';
import 'package:pocket_pal/core/services/service_locator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize core services (database, preferences, etc.)
  await ServiceLocator.init();

  runApp(
    const ProviderScope(
      child: PocketPalApp(),
    ),
  );
}
