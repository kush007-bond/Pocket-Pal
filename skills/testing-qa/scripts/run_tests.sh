#!/bin/bash
# Run tests with coverage and generate reports
# Usage: ./run_tests.sh [unit|widget|integration|all]

set -e

cd "$(dirname "$0")/../../.."

TEST_TYPE=${1:-all}

echo "🧪 Running tests: $TEST_TYPE"

run_unit_tests() {
    echo "📋 Running unit tests..."
    flutter test test/unit/ --coverage --reporter expanded
}

run_widget_tests() {
    echo "🎨 Running widget tests..."
    flutter test test/widget/ --coverage --reporter expanded
}

run_integration_tests() {
    echo "🔗 Running integration tests..."
    flutter test integration_test/ --reporter expanded
}

generate_coverage_report() {
    echo "📊 Generating coverage report..."
    if command -v genhtml &> /dev/null; then
        genhtml coverage/lcov.info -o coverage/html --quiet
        echo "✅ Coverage report generated at coverage/html/index.html"
    else
        echo "⚠️ genhtml not found. Install lcov for HTML reports."
        echo "   brew install lcov (macOS)"
        echo "   apt-get install lcov (Linux)"
    fi
}

case $TEST_TYPE in
    unit)
        run_unit_tests
        ;;
    widget)
        run_widget_tests
        ;;
    integration)
        run_integration_tests
        ;;
    all)
        run_unit_tests
        run_widget_tests
        # Integration tests are slow, run separately in CI
        echo "⚠️ Skipping integration tests. Run with: ./run_tests.sh integration"
        ;;
    *)
        echo "Unknown test type: $TEST_TYPE"
        echo "Usage: ./run_tests.sh [unit|widget|integration|all]"
        exit 1
        ;;
esac

generate_coverage_report

echo ""
echo "✅ Tests complete!"
