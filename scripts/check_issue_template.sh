#!/usr/bin/env sh
set -e

# Issue files must follow docs/agents/issue-tracker.md.
MISSING=0
for f in .scratch/*/issues/*.md; do
  [ -e "$f" ] || continue
  status=$(grep -m1 -E '^(\*\*)?Status:(\*\*)?' "$f" | sed -E 's/^(\*\*)?Status:(\*\*)?[[:space:]]*//')
  case "$status" in
    ready-for-agent)
      if ! grep -q '^## Canonical API' "$f"; then
        echo "Missing Canonical API section: $f"
        MISSING=1
      elif ! sed -n '/^## Canonical API/,$p' "$f" | grep -qE 'Model:|Repository:|Service:'; then
        echo "Canonical API section lacks concrete entries: $f"
        MISSING=1
      fi
      if ! grep -q '^## Out of scope' "$f"; then
        echo "Missing Out of scope section: $f"
        MISSING=1
      fi
      ;;
    done)
      if grep -q '^- \[ \]' "$f"; then
        echo "Done issue still has unchecked acceptance criteria: $f"
        MISSING=1
      fi
      ;;
  esac
done

if [ "$MISSING" -ne 0 ]; then
  echo "Issue template check failed."
  exit 1
fi

echo "Issue template check passed."
