#!/bin/bash
# Generate code using build_runner
# Generates: freezed classes, riverpod providers, json serialization

set -e

echo "🔧 Running build_runner..."

cd "$(dirname "$0")/../../.."

# Clean previous generated files
echo "🧹 Cleaning old generated files..."
find lib -name "*.g.dart" -type f -delete
find lib -name "*.freezed.dart" -type f -delete

# Run build_runner
echo "🏗️ Generating code..."
dart run build_runner build --delete-conflicting-outputs

echo "✅ Code generation complete!"

# Count generated files
GENERATED_COUNT=$(find lib -name "*.g.dart" -o -name "*.freezed.dart" | wc -l)
echo "📄 Generated $GENERATED_COUNT files"
