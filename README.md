# KasSewa

Aplikasi Flutter offline untuk mencatat **Perjanjian Sewa**, **Kewajiban**, **Pembayaran**, **Alokasi**, dan **Penyesuaian** sewa mobil pribadi. Data disimpan lokal; tidak ada akun atau sinkronisasi cloud.

## Dokumen

- `AGENTS.md` — aturan kerja agent, seam domain, dan guardrail.
- `GLOSSARY.md` — kosakata domain kanonik.
- `docs/canonical-api.md` — nama API/model/repository/service yang boleh dipakai.
- `docs/ui-ux-design.md` — arah UI/UX, token, komponen, dan state layar.
- `docs/agents/issue-tracker.md` — format spec/ticket di `.scratch/`.
- `docs/adr/` — keputusan arsitektur.

## Setup

```sh
flutter pub get
git config core.hooksPath .githooks
```

## Cek sebelum commit

```sh
dart format .
sh scripts/check_no_speculative_aliases.sh
sh scripts/check_issue_canonical_api.sh
sh scripts/check_ui_imports.sh
flutter analyze
flutter test
```

Pre-commit menjalankan urutan yang sama; CI tetap menjadi gate utama.

## Menjalankan

```sh
flutter run
```

Build APK debug:

```sh
flutter build apk --debug
```
