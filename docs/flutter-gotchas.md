# Flutter Gotchas (pinned)

Repo ini memakai Flutter 3.50.1 / Dart 3.14.0 dan `material_ui` 1.12.0.

- UI mengimpor `package:material_ui/material_ui.dart`; `package:flutter/material.dart` dilarang (`scripts/check_ui_imports.sh`).
- Theme API versi ini memakai `CardThemeData` dan `DialogThemeData`, bukan `CardTheme`/`DialogTheme`.
- `kDebugMode` berasal dari `package:flutter/foundation.dart`; `material_ui` tidak mengekspornya.
- `TextInputFormatter` dan `TextEditingValue` berasal dari `package:flutter/services.dart`.
- Widget test: dispose `SemanticsHandle` di body test, bukan lewat `addTearDown`.
- `flutter test` berjalan dalam debug, jadi cabang `kDebugMode` aktif di test.
- Beberapa agent/worktree paralel berebut lock SDK saat `flutter test` penuh: bisa lambat >10 menit atau OOM. Iterasi pakai `sh scripts/check.sh --fast`; suite penuh dijalankan serial di titik merge/akhir.
