#!/usr/bin/env sh
set -e

# Single entrypoint for the repo guardrail. Run `dart format .` first;
# this gate only verifies formatting.
sh scripts/check_no_speculative_aliases.sh
sh scripts/check_issue_canonical_api.sh
sh scripts/check_ui_imports.sh
sh scripts/check_ui_tokens.sh
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
