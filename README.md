# KasSewa

Aplikasi Flutter offline untuk mencatat **Perjanjian Sewa**, **Kewajiban**, **Pembayaran**, **Alokasi**, dan **Penyesuaian** sewa mobil pribadi. Data disimpan lokal; tidak ada akun atau sinkronisasi cloud.

## Dokumen

- `AGENTS.md` — aturan kerja agent, seam domain, dan guardrail.
- `GLOSSARY.md` — kosakata domain kanonik.
- `docs/canonical-api.md` — nama API/model/repository/service yang boleh dipakai.
- `DESIGN.md` — design system target: prinsip, token, komponen, navigasi, state layar, dan aksesibilitas.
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
sh scripts/check.sh
```

Pre-commit menjalankan `sh scripts/check.sh --fast` (tanpa test); CI tetap menjadi gate utama.

## Menjalankan

```sh
flutter run
```

Build APK debug:

```sh
flutter build apk --debug
```
