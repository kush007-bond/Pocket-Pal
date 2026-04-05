# UI/UX Design Skill

<skill>
name: ui-ux-design
description: Flutter UI components, theming, animations, and user experience design for Pocket Pal
version: 1.0.0
author: Pocket Pal Team
tags: [flutter, ui, ux, design, widgets, theme, animation]
</skill>

## Overview

This skill handles all user interface and experience aspects of Pocket Pal:
- Design system and theming
- Reusable widget library
- Screen layouts and navigation
- Animations and micro-interactions
- Accessibility compliance
- Responsive design patterns

## Design System

### Brand Colors

```dart
// Primary Palette
static const Color primaryBlue = Color(0xFF2563EB);
static const Color primaryLight = Color(0xFF60A5FA);
static const Color primaryDark = Color(0xFF1D4ED8);

// Accent Colors
static const Color accentPurple = Color(0xFF7C3AED);
static const Color accentTeal = Color(0xFF14B8A6);
static const Color accentOrange = Color(0xFFF97316);

// Semantic Colors
static const Color success = Color(0xFF22C55E);
static const Color warning = Color(0xFFFBBF24);
static const Color error = Color(0xFFEF4444);
static const Color info = Color(0xFF3B82F6);

// Neutrals (Light Mode)
static const Color backgroundLight = Color(0xFFF8FAFC);
static const Color surfaceLight = Color(0xFFFFFFFF);
static const Color textPrimaryLight = Color(0xFF0F172A);
static const Color textSecondaryLight = Color(0xFF64748B);

// Neutrals (Dark Mode)
static const Color backgroundDark = Color(0xFF0F172A);
static const Color surfaceDark = Color(0xFF1E293B);
static const Color textPrimaryDark = Color(0xFFF8FAFC);
static const Color textSecondaryDark = Color(0xFF94A3B8);
```

### Typography Scale

```dart
// Font Family: Inter (or system default)
// Scale based on Material Design 3

static const TextStyle displayLarge = TextStyle(
  fontSize: 57,
  fontWeight: FontWeight.w400,
  letterSpacing: -0.25,
  height: 1.12,
);

static const TextStyle headlineLarge = TextStyle(
  fontSize: 32,
  fontWeight: FontWeight.w600,
  letterSpacing: 0,
  height: 1.25,
);

static const TextStyle titleLarge = TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.w500,
  letterSpacing: 0,
  height: 1.27,
);

static const TextStyle bodyLarge = TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  letterSpacing: 0.5,
  height: 1.5,
);

static const TextStyle labelLarge = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  letterSpacing: 0.1,
  height: 1.43,
);
```

### Spacing System

```dart
// 4px base unit
abstract class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

// Border Radius
abstract class Radii {
  static const double sm = 4;
  static const double md = 8;
  static const double lg = 12;
  static const double xl = 16;
  static const double full = 999;
}
```

## Screen Layouts

### 1. Model Hub Screen

```
┌─────────────────────────────────────┐
│  ← Model Hub                    ⚙️  │ AppBar
├─────────────────────────────────────┤
│  🔍 Search models...                │ Search Bar
├─────────────────────────────────────┤
│  [All] [LLM] [Vision] [Downloaded]  │ Filter Chips
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ 🤖 Llama 3.2 3B                 │ │
│ │ General purpose LLM             │ │
│ │ 2.1 GB  •  3B params            │ │
│ │ ━━━━━━━━━━━━━━━━━━━━━ 45%      │ │ Model Card
│ │ [Cancel]            [Pause]     │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ 👁️ LLaVA 1.5 7B                 │ │
│ │ Vision + Language model         │ │
│ │ 4.5 GB  •  7B params  •  ⚠️     │ │ Warning Icon
│ │                      [Download] │ │
│ └─────────────────────────────────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ 🧠 Phi-3 Mini                   │ │
│ │ Lightweight & fast              │ │
│ │ 1.8 GB  •  3.8B params  •  ✓    │ │ Downloaded
│ │                          [Load] │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘
      [🏠] [💬] [👁️] [⚙️]              Bottom Nav
```

### 2. Chat Screen

```
┌─────────────────────────────────────┐
│  Llama 3.2 3B              🔄  ⋮   │ AppBar with model name
├─────────────────────────────────────┤
│                                     │
│  ┌─────────────────────────────┐   │
│  │ How can I help you today?   │   │ AI Message
│  └─────────────────────────────┘   │
│                                     │
│        ┌─────────────────────────┐ │
│        │ What's the weather     │ │ User Message
│        │ like in Tokyo?         │ │
│        └─────────────────────────┘ │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ ⚠️ I don't have access to   │   │
│  │ real-time information. My   │   │ AI with Warning
│  │ knowledge was last updated  │   │
│  │ in [date]. For current      │   │
│  │ weather, please check a     │   │
│  │ weather service.            │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌───────────────────────────────┐ │
│  │ ● ● ● Thinking...            │ │ Loading State
│  └───────────────────────────────┘ │
│                                     │
├─────────────────────────────────────┤
│ [📷] │ Type a message...    │ [➤] │ Input Bar
└─────────────────────────────────────┘
```

### 3. Vision Agent Overlay

```
┌─────────────────────────────────────┐
│                                     │
│     (User's current app screen)     │
│                                     │
│                                     │
│                              ┌────┐ │
│                              │ 👁️ │ │ Floating Button
│                              └────┘ │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │ Ask about this screen...    🎤 │ │ Expanded Input
│ │ ─────────────────────────────── │ │
│ │ "What does this error mean?"   │ │ Quick Suggestions
│ │ "Summarize this page"          │ │
│ │ "Help me fill this form"       │ │
│ └─────────────────────────────────┘ │
└─────────────────────────────────────┘

When analyzing:
┌─────────────────────────────────────┐
│                                     │
│    ┌───────────────────────────┐   │
│    │  📸 Analyzing screen...   │   │ Analysis Modal
│    │  ━━━━━━━━━━━━━━━━━        │   │
│    └───────────────────────────┘   │
│                                     │
└─────────────────────────────────────┘
```

### 4. Settings Screen

```
┌─────────────────────────────────────┐
│  ← Settings                         │
├─────────────────────────────────────┤
│                                     │
│  APPEARANCE                         │
│  ┌─────────────────────────────────┐│
│  │ 🌓 Theme              System ▼ ││
│  │ Aa Text Size          Medium ▼ ││
│  └─────────────────────────────────┘│
│                                     │
│  PERFORMANCE                        │
│  ┌─────────────────────────────────┐│
│  │ 🔋 Battery Saver         [OFF] ││
│  │ 🌡️ Thermal Protection    [ ON] ││
│  │ 💾 Max Model Size       Auto ▼ ││
│  └─────────────────────────────────┘│
│                                     │
│  STORAGE                            │
│  ┌─────────────────────────────────┐│
│  │ Models            4.2 GB / 32GB ││
│  │ ━━━━━━━━━━━━━━━━░░░░░░░░░░░░░░ ││
│  │ Conversations              12MB ││
│  │ [Clear Cache]  [Manage Models] ││
│  └─────────────────────────────────┘│
│                                     │
│  ABOUT                              │
│  ┌─────────────────────────────────┐│
│  │ Device Tier              High  ││
│  │ Max Params Supported      7B   ││
│  │ App Version            1.0.0   ││
│  └─────────────────────────────────┘│
│                                     │
└─────────────────────────────────────┘
```

## Widget Library

### Core Widgets

| Widget | Purpose | File |
|--------|---------|------|
| `PocketPalCard` | Elevated card with consistent styling | `widgets/cards/pocket_pal_card.dart` |
| `ModelCard` | Display model info with download status | `widgets/cards/model_card.dart` |
| `ChatBubble` | Message bubble (user/AI variants) | `widgets/chat/chat_bubble.dart` |
| `LoadingIndicator` | Shimmer and skeleton states | `widgets/feedback/loading_indicator.dart` |
| `WarningBanner` | Display limitations/warnings | `widgets/feedback/warning_banner.dart` |
| `ProgressBar` | Download/inference progress | `widgets/feedback/progress_bar.dart` |
| `FloatingActionButton` | Vision agent trigger | `widgets/buttons/vision_fab.dart` |

### Component Structure

```dart
// Example: Model Card Widget
class ModelCard extends StatelessWidget {
  final AIModel model;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;
  final VoidCallback? onLoad;

  const ModelCard({
    super.key,
    required this.model,
    this.onTap,
    this.onDownload,
    this.onDelete,
    this.onLoad,
  });

  @override
  Widget build(BuildContext context) {
    return PocketPalCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: Spacing.sm),
          _buildDescription(context),
          const SizedBox(height: Spacing.md),
          _buildMetadata(context),
          if (model.status == DownloadStatus.downloading)
            _buildProgressBar(context),
          const SizedBox(height: Spacing.md),
          _buildActions(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _ModelTypeIcon(type: model.type),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Text(
            model.name,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (model.requiresWarning) const WarningIcon(),
        if (model.isDownloaded) const DownloadedIcon(),
      ],
    );
  }

  // ... other methods
}
```

## Animation Guidelines

### Duration Standards

```dart
abstract class Durations {
  static const Duration instant = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 800);
}
```

### Curve Standards

```dart
abstract class Curves {
  static const Curve standard = Curves.easeInOutCubic;
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve bounce = Curves.elasticOut;
}
```

### Common Animations

```dart
// Chat bubble entrance
SlideTransition(
  position: Tween<Offset>(
    begin: const Offset(0, 0.3),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.enter,
  )),
  child: FadeTransition(
    opacity: _controller,
    child: chatBubble,
  ),
);

// Loading shimmer
Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: Container(
    height: 100,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(Radii.md),
    ),
  ),
);

// Thinking dots animation
AnimatedBuilder(
  animation: _controller,
  builder: (context, child) {
    return Row(
      children: List.generate(3, (index) {
        return Transform.translate(
          offset: Offset(0, -4 * sin((_controller.value * 2 * pi) + (index * 0.5))),
          child: const Dot(),
        );
      }),
    );
  },
);
```

## Accessibility

### Requirements Checklist

- [ ] All interactive elements have minimum 48x48 touch targets
- [ ] Color contrast ratios meet WCAG AA (4.5:1 for text)
- [ ] All images have semantic labels
- [ ] Screen reader announces state changes
- [ ] Supports dynamic type scaling (up to 200%)
- [ ] No information conveyed by color alone
- [ ] Focus indicators visible in keyboard navigation

### Semantic Labels

```dart
Semantics(
  label: 'Download ${model.name}, ${model.sizeInGb} gigabytes',
  button: true,
  child: DownloadButton(model: model),
);

Semantics(
  label: 'AI response: ${message.content}',
  child: ChatBubble(message: message),
);
```

## Responsive Design

### Breakpoints

```dart
abstract class Breakpoints {
  static const double mobile = 600;
  static const double tablet = 900;
  static const double desktop = 1200;
}

// Usage
class ResponsiveBuilder extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= Breakpoints.desktop && desktop != null) {
      return desktop!;
    } else if (width >= Breakpoints.tablet && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}
```

## File Structure

```
lib/
├── features/
│   ├── model_hub/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── model_hub_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── model_card.dart
│   │   │   │   ├── model_filter_chips.dart
│   │   │   │   └── model_search_bar.dart
│   │   │   └── controllers/
│   │   │       └── model_hub_controller.dart
│   ├── chat/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── chat_screen.dart
│   │   │   ├── widgets/
│   │   │   │   ├── chat_bubble.dart
│   │   │   │   ├── chat_input.dart
│   │   │   │   ├── thinking_indicator.dart
│   │   │   │   └── limitation_banner.dart
│   │   │   └── controllers/
│   │   │       └── chat_controller.dart
│   ├── vision_agent/
│   │   └── presentation/
│   │       ├── widgets/
│   │       │   ├── vision_fab.dart
│   │       │   ├── vision_overlay.dart
│   │       │   └── screen_analysis_card.dart
│   │       └── controllers/
│   │           └── vision_controller.dart
│   └── settings/
│       └── presentation/
│           ├── screens/
│           │   └── settings_screen.dart
│           └── widgets/
│               ├── settings_tile.dart
│               └── storage_usage_card.dart
│
├── core/
│   ├── theme/
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   ├── app_typography.dart
│   │   └── app_spacing.dart
│   └── widgets/
│       ├── buttons/
│       ├── cards/
│       ├── feedback/
│       └── inputs/
```

## Testing

### Widget Test Template

```dart
void main() {
  group('ModelCard', () {
    testWidgets('displays model name and size', (tester) async {
      final model = AIModel(
        id: '1',
        name: 'Test Model',
        fileSizeBytes: 2147483648, // 2GB
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ModelCard(model: model),
          ),
        ),
      );

      expect(find.text('Test Model'), findsOneWidget);
      expect(find.text('2.0 GB'), findsOneWidget);
    });

    testWidgets('shows download button when not downloaded', (tester) async {
      // ...
    });

    testWidgets('shows progress when downloading', (tester) async {
      // ...
    });
  });
}
```

### Golden Tests

```dart
testWidgets('ModelCard matches golden', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: ModelCard(model: testModel),
      ),
    ),
  );

  await expectLater(
    find.byType(ModelCard),
    matchesGoldenFile('goldens/model_card.png'),
  );
});
```
