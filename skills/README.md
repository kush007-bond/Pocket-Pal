# Pocket Pal Agent Skills

This directory contains specialized agent skills for developing the Pocket Pal mobile application - an on-device AI assistant with vision capabilities.

## Available Skills

| Skill | Description | Key Topics |
|-------|-------------|------------|
| [core-architecture](./core-architecture/SKILL.md) | Backend architecture, data layer, inference engine integration | Clean Architecture, FFI, Repositories, Use Cases |
| [ui-ux-design](./ui-ux-design/SKILL.md) | Flutter UI components, theming, animations | Design System, Widgets, Accessibility, Responsive |
| [model-management](./model-management/SKILL.md) | AI model discovery, downloading, safety validation | Model Hub, Safety Limits, Storage, Catalog |
| [vision-agent](./vision-agent/SKILL.md) | Screen capture, vision model integration | Screen Capture, OCR, Overlay UI, Privacy |
| [device-optimization](./device-optimization/SKILL.md) | Performance monitoring, thermal management | Thermal, Battery, Memory, Profiling |
| [testing-qa](./testing-qa/SKILL.md) | Testing strategies and quality assurance | Unit Tests, Widget Tests, Integration, CI/CD |

## Skill Structure

Each skill follows this structure:

```
skill-name/
├── SKILL.md           # Required: Metadata, instructions, and guidelines
├── scripts/           # Optional: Automation scripts (bash/python)
├── assets/            # Optional: Templates, images, code snippets
└── references/        # Optional: Detailed documentation
```

## Quick Reference

### Core Architecture
- Clean Architecture with Domain, Data, Presentation layers
- Riverpod for state management
- FFI bindings for native inference engines (llama.cpp)
- Repository pattern with Either type for error handling

### UI/UX Design
- Material Design 3 theming
- Design tokens in `references/design_tokens.dart`
- Responsive breakpoints: mobile (600), tablet (900), desktop (1200)
- Accessibility: 48px touch targets, WCAG AA contrast

### Model Management
- Device tiers: Entry (4GB/1B), Mid (6-8GB/3B), High (8-12GB/7B), Ultra (12GB+/13B)
- Safety checks before download with warning dialogs
- Resumable downloads with checksum verification
- Always show model limitations to users

### Vision Agent
- Platform screen capture: MediaProjection (Android), ReplayKit (iOS)
- In-memory processing only - no screenshot storage
- Sensitive app detection and blocking
- Quick suggestion chips for common queries

### Device Optimization
- Thermal states: nominal, fair, serious, critical, emergency
- Battery-aware inference configs: high performance, balanced, battery saver
- Memory monitoring with automatic model unloading
- Performance metrics: tokens/sec, memory usage, thermal state

### Testing
- 70% unit tests, 25% widget tests, 5% E2E tests
- Minimum coverage: 90% domain, 80% data, 75% overall
- Mock providers in `test/mocks/`
- CI/CD with GitHub Actions

## Common Commands

```bash
# Generate code (freezed, riverpod, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# Run all tests with coverage
flutter test --coverage

# Create new feature module
./skills/core-architecture/scripts/create_feature.sh feature_name

# Validate GGUF model file
python ./skills/model-management/scripts/validate_model.py model.gguf

# Run specific test suite
./skills/testing-qa/scripts/run_tests.sh unit
```

## Getting Started

1. Read the [PRD](../docs/PRD.md) for product requirements
2. Review the [Architecture](../docs/ARCHITECTURE.md) for system design
3. Choose relevant skills based on your task
4. Follow the coding standards and patterns defined in each skill

## Contributing

When adding new skills:
1. Create a new directory under `skills/`
2. Add a `SKILL.md` with the required metadata header
3. Include code examples and guidelines
4. Add scripts for automation if applicable
5. Update this README with the new skill
