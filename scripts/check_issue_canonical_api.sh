#!/usr/bin/env sh
set -e

# Issue files that are ready for implementation must declare their Canonical API.
MISSING=0
for f in .scratch/*/issues/*.md; do
  [ -e "$f" ] || continue
  if grep -q '^\*\*Status:\*\* ready-for-agent' "$f"; then
    if ! grep -q '^## Canonical API' "$f"; then
      echo "Missing Canonical API section: $f"
      MISSING=1
    fi
  fi
done

if [ "$MISSING" -ne 0 ]; then
  echo "Issue canonical API check failed."
  exit 1
fi

echo "Issue canonical API check passed."