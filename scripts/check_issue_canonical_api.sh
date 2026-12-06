#!/usr/bin/env sh
set -e

# Issue files that are ready for implementation must declare their Canonical API.
MISSING=0
for f in .scratch/*/issues/*.md; do
  [ -e "$f" ] || continue
  if grep -Eq '^(\*\*)?Status:(\*\*)?[[:space:]]+ready-for-agent' "$f"; then
    if ! grep -q '^## Canonical API' "$f"; then
      echo "Missing Canonical API section: $f"
      MISSING=1
      continue
    fi
    # Require concrete canonical entries, not just a pointer to docs.
    if ! sed -n '/^## Canonical API/,$p' "$f" | grep -qE 'Model:|Repository:|Service:'; then
      echo "Canonical API section lacks concrete entries: $f"
      MISSING=1
    fi
    if sed -n '/^## Canonical API/,$p' "$f" | grep -q 'Lihat `docs/canonical-api.md` dan sesuaikan'; then
      # Allow only if concrete entries also present (already checked above).
      :
    fi
  fi
done

if [ "$MISSING" -ne 0 ]; then
  echo "Issue canonical API check failed."
  exit 1
fi

echo "Issue canonical API check passed."