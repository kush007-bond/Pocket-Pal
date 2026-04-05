import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:pocket_pal/presentation/router/routes.dart';
import 'package:pocket_pal/presentation/pages/home/home_page.dart';
import 'package:pocket_pal/presentation/pages/model_hub/model_hub_page.dart';
import 'package:pocket_pal/presentation/pages/chat/chat_page.dart';
import 'package:pocket_pal/presentation/pages/settings/settings_page.dart';

/// App router configuration using GoRouter.
final GoRouter appRouter = GoRouter(
  initialLocation: Routes.home,
  debugLogDiagnostics: true,
  routes: [
    // Home/Dashboard
    GoRoute(
      path: Routes.home,
      name: 'home',
      builder: (context, state) => const HomePage(),
    ),

    // Model Hub
    GoRoute(
      path: Routes.modelHub,
      name: 'models',
      builder: (context, state) => const ModelHubPage(),
      routes: [
        GoRoute(
          path: ':id',
          name: 'model-details',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ModelHubPage(selectedModelId: id);
          },
        ),
      ],
    ),

    // Chat
    GoRoute(
      path: Routes.chat,
      name: 'chat',
      builder: (context, state) => const ChatPage(),
      routes: [
        GoRoute(
          path: ':id',
          name: 'chat-conversation',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return ChatPage(conversationId: id);
          },
        ),
      ],
    ),

    // Settings
    GoRoute(
      path: Routes.settings,
      name: 'settings',
      builder: (context, state) => const SettingsPage(),
    ),
  ],

  // Error page
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Page Not Found')),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Page not found',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            state.uri.toString(),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go(Routes.home),
            child: const Text('Go Home'),
          ),
        ],
      ),
    ),
  ),
);
