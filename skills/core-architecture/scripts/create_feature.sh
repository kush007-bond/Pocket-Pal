#!/bin/bash
# Create a new feature module with standard structure
# Usage: ./create_feature.sh feature_name

set -e

if [ -z "$1" ]; then
    echo "Usage: ./create_feature.sh <feature_name>"
    echo "Example: ./create_feature.sh user_profile"
    exit 1
fi

FEATURE_NAME=$1
FEATURE_PATH="lib/features/$FEATURE_NAME"

echo "🚀 Creating feature: $FEATURE_NAME"

# Create directory structure
mkdir -p "$FEATURE_PATH/domain/entities"
mkdir -p "$FEATURE_PATH/domain/repositories"
mkdir -p "$FEATURE_PATH/domain/usecases"
mkdir -p "$FEATURE_PATH/data/datasources"
mkdir -p "$FEATURE_PATH/data/models"
mkdir -p "$FEATURE_PATH/data/repositories"
mkdir -p "$FEATURE_PATH/presentation/screens"
mkdir -p "$FEATURE_PATH/presentation/widgets"
mkdir -p "$FEATURE_PATH/presentation/controllers"

# Create barrel files
echo "// $FEATURE_NAME domain exports" > "$FEATURE_PATH/domain/domain.dart"
echo "// $FEATURE_NAME data exports" > "$FEATURE_PATH/data/data.dart"
echo "// $FEATURE_NAME presentation exports" > "$FEATURE_PATH/presentation/presentation.dart"

# Create feature barrel file
cat > "$FEATURE_PATH/${FEATURE_NAME}.dart" << EOF
/// $FEATURE_NAME feature module
library ${FEATURE_NAME};

export 'domain/domain.dart';
export 'data/data.dart';
export 'presentation/presentation.dart';
EOF

echo "✅ Feature '$FEATURE_NAME' created at $FEATURE_PATH"
echo ""
echo "Directory structure:"
find "$FEATURE_PATH" -type d | sed 's/^/  /'
