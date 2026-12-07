#!/usr/bin/env sh
set -e

# UI design-token guardrail. Rules live in docs/ui-ux-design.md.

if grep -RInE --exclude=app_theme.dart \
  'Colors\.|Color\(0x|Color\.fromARGB|Color\.fromRGBO' lib/ui; then
  echo "Hardcoded color found in UI widget; use ColorScheme tokens (docs/ui-ux-design.md)."
  exit 1
fi

if grep -RIn --exclude=app_theme.dart 'OutlineInputBorder' lib/ui; then
  echo "Explicit input border found; input styling belongs in app_theme.dart."
  exit 1
fi

if grep -RInE \
  'textTheme\.(displayLarge|displayMedium|displaySmall|headlineLarge|headlineSmall|titleLarge|titleSmall|bodyLarge|bodySmall|labelLarge|labelMedium)' \
  lib/ui; then
  echo "Text theme role outside the four documented roles; use headlineMedium, titleMedium, bodyMedium, or labelSmall."
  exit 1
fi

if grep -RIn --exclude=app_theme.dart 'fontSize:' lib/ui; then
  echo "Hardcoded fontSize found; use a textTheme role (docs/ui-ux-design.md)."
  exit 1
fi

if grep -RInE --exclude=app_theme.dart --exclude=tokens.dart \
  'BorderRadius\.circular\([0-9]|Radius\.circular\([0-9]' lib/ui; then
  echo "Hardcoded radius found; use AppRadius tokens."
  exit 1
fi

if grep -RInE \
  'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b(4|8|12|16|20|24|32)(\.0)?\b' \
  lib/ui/features lib/ui/core/widgets; then
  echo "Hardcoded spacing found; use AppSpacing tokens."
  exit 1
fi

if grep -RInE 'SizedBox\((height|width): [0-9]' lib/ui/features lib/ui/core/widgets; then
  echo "Hardcoded SizedBox dimension found; use AppSpacing tokens."
  exit 1
fi

if grep -RPzo --exclude=app_theme.dart --exclude=tokens.dart 'TextStyle\(\s*\n?\s*[a-zA-Z_]+:' lib/ui | grep -q 'TextStyle'; then
  echo "Raw TextStyle with named args found; use a textTheme role (docs/ui-ux-design.md)."
  exit 1
fi

# Ikon sukses (centang) di SnackBar wajib dibungkus ExcludeSemantics (docs/ui-ux-design.md §7).
if grep -RIn 'Icon(Icons.check_circle_outline)' lib/ui | grep -v 'ExcludeSemantics'; then
  echo "Unwrapped success icon found; wrap with ExcludeSemantics (docs/ui-ux-design.md §7)."
  exit 1
fi

echo "UI design tokens are used consistently."
