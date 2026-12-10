#!/usr/bin/env bash
set -euo pipefail

echo "Running quality checks"

dart format --output=none .
flutter analyze

echo "Quality checks passed"