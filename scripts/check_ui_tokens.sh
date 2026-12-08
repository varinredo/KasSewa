#!/usr/bin/env sh
set -e

# UI design-token guardrail. Rules live in DESIGN.md
# (COL-01, TYP-01, TYP-04, TYP-06, VIS-01, SPC-01, CPY-11, A11Y-04).

if grep -RInE --exclude=app_theme.dart \
  'Colors\.|Color\(0x|Color\.fromARGB|Color\.fromRGBO' lib/ui; then
  echo "Hardcoded color found in UI widget; use ColorScheme tokens (DESIGN.md COL-01)."
  exit 1
fi

if grep -RIn --exclude=app_theme.dart 'fontFamily' lib/ui; then
  echo "Explicit font family found; set the family once in app_theme.dart (DESIGN.md TYP-06)."
  exit 1
fi

if grep -RIn --exclude=app_theme.dart 'OutlineInputBorder' lib/ui; then
  echo "Explicit input border found; input styling belongs in app_theme.dart (DESIGN.md VIS-01)."
  exit 1
fi

if grep -RInE \
  'textTheme\.(displayLarge|displayMedium|displaySmall|headlineLarge|headlineSmall|titleLarge|titleSmall|bodyLarge|bodySmall|labelLarge|labelMedium)' \
  lib/ui; then
  echo "Text theme role outside the four documented roles; use headlineMedium, titleMedium, bodyMedium, or labelSmall (DESIGN.md TYP-01)."
  exit 1
fi

if grep -RIn --exclude=app_theme.dart 'fontSize:' lib/ui; then
  echo "Hardcoded fontSize found; use a textTheme role (DESIGN.md TYP-04)."
  exit 1
fi

if grep -RInE --exclude=app_theme.dart --exclude=tokens.dart \
  'BorderRadius\.circular\([0-9]|Radius\.circular\([0-9]' lib/ui; then
  echo "Hardcoded radius found; use AppRadius tokens (DESIGN.md VIS-01)."
  exit 1
fi

# -z + [^)] spans newlines, so multi-line constructor args are caught too.
if grep -RPzrl \
  'EdgeInsets\.(all|symmetric|only|fromLTRB)\([^)]*\b(4|8|12|16|20|24|32)(\.0)?\b' \
  lib/ui/features lib/ui/core/widgets; then
  echo "Hardcoded spacing found; use AppSpacing tokens (DESIGN.md SPC-01)."
  exit 1
fi

if grep -RPzrl 'SizedBox\(\s*(height|width):\s*[0-9]' lib/ui/features lib/ui/core/widgets; then
  echo "Hardcoded SizedBox dimension found; use AppSpacing tokens (DESIGN.md SPC-01)."
  exit 1
fi

if grep -RPzo --exclude=app_theme.dart --exclude=tokens.dart 'TextStyle\(\s*\n?\s*[a-zA-Z_]+:' lib/ui | grep -q 'TextStyle'; then
  echo "Raw TextStyle with named args found; use a textTheme role (DESIGN.md TYP-01)."
  exit 1
fi

# Ikon sukses (centang) di SnackBar wajib dibungkus ExcludeSemantics (DESIGN.md A11Y-04).
if grep -RIn 'Icon(Icons.check_circle_outline)' lib/ui | grep -v 'ExcludeSemantics'; then
  echo "Unwrapped success icon found; wrap with ExcludeSemantics (DESIGN.md A11Y-04)."
  exit 1
fi

# Istilah lama di string literal UI (DESIGN.md CPY-11, GLOSSARY.md).
if grep -RInE "[\"'][^\"']*(Kewajiban|Perjanjian Sewa|Periode Sewa)" lib/ui; then
  echo "Legacy UI vocabulary in a string literal; use Tagihan, Sewa, or Periode (GLOSSARY.md, DESIGN.md CPY-11)."
  exit 1
fi

# Istilah UI terlarang (DESIGN.md CPY-11).
if grep -RInE 'invoice|Invoice|transaksi|Transaksi|cicilan|Cicilan' lib/ui; then
  echo "Forbidden UI vocabulary; use Tagihan, Pembayaran, or Rincian (DESIGN.md CPY-11)."
  exit 1
fi

# Pesan error generik tanpa tindakan (DESIGN.md CPY-11).
if grep -RIn 'Terjadi kesalahan' lib/ui; then
  echo "Generic error copy without an action; say what failed and what to do (DESIGN.md CPY-11)."
  exit 1
fi

# Detail teknis mentah tidak boleh dirender langsung ke UI (DESIGN.md CMP-04).
if grep -RInE "Text\([^)]*(e|error)\.toString\(\)" lib/ui; then
  echo "Raw error detail rendered in UI; pass it to ErrorRetry.details (debug only) (DESIGN.md CMP-04)."
  exit 1
fi

echo "UI design tokens are used consistently."
