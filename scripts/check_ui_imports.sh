#!/usr/bin/env sh
set -e

# UI must use the bundled material_ui package, not Flutter's legacy material import.
if grep -RInE "import[[:space:]]+'package:flutter/material\.dart'" lib/; then
  echo "Import package:flutter/material.dart is not allowed; use package:material_ui/material_ui.dart."
  exit 1
fi

echo "UI imports use material_ui."
