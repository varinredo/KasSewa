## Agent skills

### Issue tracker

Issues and specs for this repo live as local markdown files under `.scratch/`. See `docs/agents/issue-tracker.md`.

### Triage labels

Uses the default triage role labels (`needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`). See `docs/agents/triage-labels.md`.

### Domain docs

Single-context domain docs (`GLOSSARY.md` + `docs/adr/` at repo root). See `docs/agents/domain.md`.

### UI/UX

Arah desain: `docs/ui-ux-design.md` (token §2, komponen §3, state layar §6, Riwayat Kewajiban §5.6, aksesibilitas §7). UI memakai `package:material_ui/material_ui.dart`, bukan `package:flutter/material.dart`.

### Flutter

Pinned-version gotchas: `docs/flutter-gotchas.md`.

### Coding standards

Judgement-call rules: `CODING_STANDARDS.md`. Domain seam: `lib/domain/` (pure Dart; port `KasSewaRepository` + `Clock`). Guardrail: `sh scripts/check.sh` (CI penuh; pre-commit memakai `--fast`) — run `dart format .` before committing. Aktifkan hook lokal sekali per clone: `git config core.hooksPath .githooks`. Hapus file uji sementara (`_*`) sebelum commit.

### Canonical API

Nama API kanonik domain: `docs/canonical-api.md`.

### Notifikasi lokal

Paket tersedia: `flutter_local_notifications` + `timezone`. Seam domain: `lib/domain/services/pengingat_scheduler.dart`; adapter platform: `lib/data/notifications/local_pengingat_scheduler.dart`. CI tetap menjadi gate utama.
