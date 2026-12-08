#!/usr/bin/env sh
set -e

# Single entrypoint for the repo guardrail. Run `dart format .` first;
# this gate only verifies formatting. Pass --fast to skip the test suite
# (used by the pre-commit hook).
sh scripts/check_no_speculative_aliases.sh
sh scripts/check_issue_template.sh
sh scripts/check_ui_imports.sh
sh scripts/check_ui_tokens.sh
dart format --output=none --set-exit-if-changed .
flutter analyze --fatal-infos
if [ "$1" != "--fast" ]; then
  flutter test
fi
