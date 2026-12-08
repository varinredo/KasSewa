# Project Folders Structure Blueprint

Panduan struktur folder KasSewa: apa isi tiap direktori, di mana file baru diletakkan, dan aturan yang menjaga konsistensinya.

**Konfigurasi dokumen:** auto-detect · ASCII tree · kedalaman 4 · file counts: ya · generated folders: tidak · file patterns: ya · templates: ya

**Terakhir diperbarui:** 2026-12-08

---

## 1. Structural Overview

Hasil deteksi:

| Pertanyaan | Hasil | Bukti |
| --- | --- | --- |
| Jenis project | **Flutter** (Dart 3.14, Flutter 3.50.1) | `pubspec.yaml`, `android/`, `lib/`, `test/` |
| Monorepo? | **Tidak** | Satu package root; `.widget_preview/` hanyalah scaffold lokal yang di-generate dan di-gitignore |
| Microservices? | **Tidak** | Aplikasi mobile offline tunggal, tanpa service/deployment terpisah |
| Frontend? | **Ya** | Seluruh UI di `lib/ui/`; tidak ada aset web yang di-commit (`/web/` di-gitignore) |

Arsitektur yang tercermin dari struktur folder: **layered architecture** dengan seam domain eksplisit.

- `lib/domain/` — lapisan domain: model, port repository, service bisnis, dan clock. Pure Dart, tanpa import Flutter.
- `lib/data/` — adapter platform: implementasi repository ke file JSON, gateway backup, scheduler notifikasi lokal.
- `lib/ui/` — lapisan presentasi: shell navigasi, token/tema/komponen bersama, dan satu folder per fitur.
- `test/` mencerminkan pembagian yang sama (`domain`, `data`, `ui`, `helpers`).
- Dokumentasi keputusan dan kosakata hidup di level root (`AGENTS.md`, `GLOSSARY.md`, `CODING_STANDARDS.md`, `docs/`), bukan di dalam kode.
- Pekerjaan per fitur dilacak sebagai markdown di `.scratch/<fitur>/` (spec + issue), bukan di issue tracker eksternal.

Isi repo pragmatis: satu aplikasi, satu package, satu target platform yang aktif (Android). Scaffold `.widget_preview/` adalah tooling lokal untuk preview widget dan tidak di-commit.

---

## 2. Directory Visualization

Tree kedalaman 4, tanpa folder generated (`build/`, `.dart_tool/`, `.idea/`, `.widget_preview/build/`, `.widget_preview/.dart_tool/`).

```
kassewa/
├── lib/                                  # Kode aplikasi Dart
│   ├── main.dart                         # Composition root: repository, scheduler, service
│   ├── app.dart                          # MaterialApp + theme
│   ├── domain/                           # Pure Dart, tanpa Flutter
│   │   ├── models/                       # Entitas + state domain
│   │   ├── repositories/                 # Port KasSewaRepository
│   │   └── services/                     # KasSewaService, Clock, port scheduler & backup
│   ├── data/                             # Adapter implementasi port domain
│   │   ├── files/                        # Gateway file untuk backup
│   │   ├── notifications/                # Scheduler notifikasi lokal
│   │   └── repositories/                 # Repository JSON file
│   └── ui/
│       ├── app_shell.dart                # Bottom navigation + tab lifecycle
│       ├── core/                         # Tema, token, formatter, widget bersama
│       │   └── widgets/
│       └── features/                     # Satu folder per fitur layar
│           ├── home/
│           ├── kewajiban/
│           ├── payment/
│           ├── pembayaran/
│           ├── settings/
│           └── setup/
├── test/                                 # Tes Dart, mirror struktur lib
│   ├── data/
│   ├── domain/
│   ├── helpers/                          # Fake bersama
│   ├── ui/
│   └── widget_test.dart                  # Smoke test aplikasi
├── docs/                                 # Dokumentasi teknis & keputusan
│   ├── adr/                              # Architecture Decision Records
│   └── agents/                           # Aturan kerja agent & issue tracker
├── scripts/                              # Guardrail shell
├── assets/
│   └── branding/                         # Ikon aplikasi (PNG + SVG + lisensi)
├── android/                              # Platform Android
│   ├── app/
│   │   └── src/
│   │       ├── debug/
│   │       ├── main/
│   │       └── profile/
│   └── gradle/
│       └── wrapper/
├── .github/
│   └── workflows/                        # CI
├── .githooks/                            # Pre-commit hook
└── .scratch/                             # Issue tracker lokal (markdown)
    ├── bersihkan-alias-spekulatif/
    ├── catatan-servis/
    ├── kassewa-v1/
    └── ui-ux-improvements/
```

File root yang penting: `AGENTS.md`, `CODING_STANDARDS.md`, `GLOSSARY.md`, `README.md`, `analysis_options.yaml`, `pubspec.yaml`, `pubspec.lock`, `.metadata`, `kassewa.iml`.

> Folder generated yang sengaja tidak ditampilkan: `build/`, `.dart_tool/`, `.idea/`, `.flutter-plugins-dependencies`, dan `.widget_preview/` (seluruhnya di-gitignore atau artefak build).

---

## 3. Key Directory Analysis

### 3.1 `lib/` — kode aplikasi (44 file Dart)

| Path | File | Peran |
| --- | --- | --- |
| `lib/main.dart` | 1 | Composition root: membuat `FileKasSewaRepository`, `LocalPengingatScheduler`, `KasSewaService`, lalu `runApp`. |
| `lib/app.dart` | 1 | `KasSewaApp`: `MaterialApp`, theme light/dark, `AppShell` sebagai home. |
| `lib/domain/` | 12 | Seam domain murni. |
| `lib/data/` | 3 | Adapter platform. |
| `lib/ui/` | 27 | Presentasi. |

#### Domain (`lib/domain/`)

- `models/` (7): `perjanjian_sewa.dart`, `kewajiban.dart`, `pembayaran.dart`, `penyesuaian.dart`, `pengaturan_pengingat.dart`, `dashboard_state.dart`, `backup_data.dart`.
- `repositories/` (1): `kassewa_repository.dart` — port data.
- `services/` (4):
  - `kassewa_service.dart` — logika bisnis utama, dibagi marker `// ---------- ... ----------` (Perjanjian Sewa lifecycle, Perubahan tarif, Pembayaran, Penyesuaian, Kewajiban).
  - `clock.dart` — abstraksi waktu (`Clock`).
  - `pengingat_scheduler.dart` — port penjadwalan pengingat.
  - `backup_file_gateway.dart` — port akses file backup.

Aturan: tanpa import Flutter; waktu lewat `Clock`; data lewat `KasSewaRepository`.

#### Data (`lib/data/`)

- `repositories/file_kassewa_repository.dart` — persistensi JSON (termasuk mapping JSON model).
- `files/local_backup_file_gateway.dart` — implementasi gateway file.
- `notifications/local_pengingat_scheduler.dart` — adapter `flutter_local_notifications` + `timezone`.

Adapter di sini tipis: validasi bisnis tetap di domain.

#### UI (`lib/ui/`)

- `app_shell.dart` — tab `beranda`, `kewajiban`, `pembayaran`, `pengaturan` via `AppTab`, dengan `KeyedSubtree` untuk reload per tab.
- `core/` (6 file): `app_tab.dart`, `app_theme.dart`, `content_width.dart`, `formatters.dart`, `ribuan_input_formatter.dart`, `tokens.dart`.
- `core/widgets/` (8): `confirm_dialog.dart`, `empty_state.dart`, `error_retry.dart`, `loading_view.dart`, `money_field.dart`, `section_card.dart`, `stat_tile.dart`, `status_chip.dart`.
- `features/` (12 file):
  - `home/` (2): `home_screen.dart`, `home_view_model.dart`.
  - `kewajiban/` (3): `kewajiban_list_screen.dart`, `penyesuaian_dialog.dart`, `penyesuaian_labels.dart`.
  - `payment/` (1): `payment_screen.dart` — form catat/edit pembayaran.
  - `pembayaran/` (1): `pembayaran_list_screen.dart` — riwayat pembayaran.
  - `settings/` (3): `settings_screen.dart`, `settings_view_model.dart`, `ubah_tarif_dialog.dart`.
  - `setup/` (2): `setup_screen.dart`, `setup_view_model.dart`.

Perhatikan pembagian `payment/` vs `pembayaran/`: yang pertama adalah layar form, yang kedua layar daftar riwayat. Jangan digabung tanpa alasan.

Aturan UI: impor `package:material_ui/material_ui.dart` (bukan `package:flutter/material.dart`); token dari `tokens.dart`; state loading/empty/error memakai widget bersama.

### 3.2 `test/` — 27 file

- `test/domain/` (11): perilaku domain per topik (`kassewa_pembayaran_test.dart`, `kassewa_perjanjian_lifecycle_test.dart`, `kassewa_pengingat_test.dart`, dll.).
- `test/ui/` (13): widget test per layar/komponen (`kewajiban_list_screen_test.dart`, `money_field_test.dart`, `accessibility_smoke_test.dart`, dll.).
- `test/data/` (1): `file_kassewa_repository_test.dart`.
- `test/helpers/fakes.dart`: fake repository, clock, scheduler, gateway.
- `test/widget_test.dart`: smoke test aplikasi.

Pola: satu file tes per subjek, nama file = nama subjek + `_test.dart`; helper bersama hanya di `helpers/`.

### 3.3 `docs/`

| File | Isi |
| --- | --- |
| `docs/adr/0001-satu-perjanjian-sewa-per-data.md` | Keputusan: satu Perjanjian Sewa per data. |
| `docs/canonical-api.md` | Daftar nama API/model/repository/service kanonik. |
| `DESIGN.md` | Prinsip, token, komponen, navigasi, state layar, aksesibilitas. |
| `docs/flutter-gotchas.md` | Jebakan versi Flutter/material_ui yang di-pin. |
| `docs/agents/domain.md` | Cara agent mengonsumsi glossary + ADR. |
| `docs/agents/issue-tracker.md` | Format spec/ticket di `.scratch/`. |
| `docs/agents/triage-labels.md` | Label triage. |

### 3.4 `scripts/`

- `check.sh` — entrypoint guardrail: alias, template issue, import UI, token UI, format, analyze, test.
- `check_no_speculative_aliases.sh` — larangan alias API spekulatif.
- `check_issue_template.sh` — validasi template issue.
- `check_ui_imports.sh` — larangan `package:flutter/material.dart` di UI.
- `check_ui_tokens.sh` — validasi pemakaian token.

### 3.5 `assets/`

- `assets/branding/` — ikon aplikasi dalam PNG dan SVG (`app_icon`, foreground, monochrome) plus `LICENSES.md`.
- Saat ini `pubspec.yaml` belum mendeklarasikan `assets:`; aset branding dipakai untuk pembuatan ikon launcher Android, bukan runtime Flutter.

### 3.6 `android/`

Scaffold platform Android standar: `app/src/main/` (manifest, `MainActivity.kt`, resource ikon dan style), `debug/`, `profile/`, Gradle wrapper. Satu-satunya target platform yang aktif; `/web/` dan `/linux/` di-gitignore.

### 3.7 `.scratch/` — issue tracker lokal

Satu direktori per fitur:

```
.scratch/<feature-slug>/
├── spec.md
└── issues/
    ├── 01-<slug>.md
    ├── 02-<slug>.md
    └── ...
```

Fitur yang ada: `kassewa-v1`, `ui-ux-improvements`, `catatan-servis`, `bersihkan-alias-spekulatif`. Issue memuat `Status:`, Canonical API, Out of scope, acceptance criteria, dan `## Comments` di akhir.

### 3.8 `.widget_preview/` (generated, gitignored)

Scaffold `flutter widget-preview` untuk preview widget berisi package Flutter sendiri. Bukan bagian source aplikasi; jangan menaruh logika produk di sini.

---

## 4. File Placement Patterns

| Artefak | Lokasi | Catatan |
| --- | --- | --- |
| Model domain baru | `lib/domain/models/<model>.dart` | Lanjut ke port, adapter, fakes, `docs/canonical-api.md`, tes. |
| Method/port repository | `lib/domain/repositories/kassewa_repository.dart` | Implementasi di `lib/data/repositories/file_kassewa_repository.dart`. |
| Logika bisnis | `lib/domain/services/kassewa_service.dart` | Cari marker seksi sebelum edit. |
| Abstraksi waktu/scheduler/backup | `lib/domain/services/<nama>.dart` | Port saja, tanpa dependensi platform. |
| Adapter platform | `lib/data/<kemampuan>/<nama>.dart` | Contoh: `files/`, `notifications/`, `repositories/`. |
| Widget bersama | `lib/ui/core/widgets/<nama>.dart` | Dipakai ≥ 2 fitur; jika hanya satu fitur, taruh di fitur itu. |
| Token/tema/formatter | `lib/ui/core/` | `tokens.dart`, `app_theme.dart`, `formatters.dart`. |
| Layar + view model | `lib/ui/features/<fitur>/<nama>_screen.dart` / `_view_model.dart` | Satu folder per fitur; dialog ikut fitur terkait. |
| Tes domain | `test/domain/<topik>_test.dart` | Satu file per perilaku/topik. |
| Tes widget | `test/ui/<widget>_test.dart` | |
| Tes data | `test/data/<subjek>_test.dart` | |
| Fake/helper tes | `test/helpers/fakes.dart` | |
| Dokumentasi API kanonik | `docs/canonical-api.md` | Wajib saat menambah/mengubah API. |
| Keputusan arsitektur | `docs/adr/NNNN-<slug>.md` | Nomor urut, satu keputusan per file. |
| Spec fitur | `.scratch/<fitur>/spec.md` | |
| Issue implementasi | `.scratch/<fitur>/issues/NN-<slug>.md` | Nomor dari `01`, satu tiket per file. |
| Guardrail baru | `scripts/check_*.sh` + panggilan di `scripts/check.sh` | |

Alur dependensi: `ui` → `domain` (service/model); `data` → `domain` (mengimplementasikan port); `main.dart` merakit semuanya. Domain tidak boleh mengimpor `data` atau `ui`.

---

## 5. Naming and Organization Conventions

### File naming

| Jenis | Pola | Contoh |
| --- | --- | --- |
| Dart source | `snake_case.dart` | `pembayaran_list_screen.dart` |
| Tes | `<subjek>_test.dart` | `kassewa_pembayaran_edit_test.dart` |
| Dokumen | `kebab-case.md` | `canonical-api.md` |
| ADR | `NNNN-<slug>.md` | `0001-satu-perjanjian-sewa-per-data.md` |
| Issue | `NN-<slug>.md` | `02-catat-pembayaran-alokasi-fifo-riwayat.md` |
| Script | `check_<aspek>.sh` | `check_ui_tokens.sh` |

### Kosakata

- Istilah domain memakai Bahasa Indonesia sesuai `GLOSSARY.md`: `PerjanjianSewa`, `Kewajiban`, `Pembayaran`, `Penyesuaian`, `Alokasi`, `Pengingat`.
- Infrastruktur teknis memakai Bahasa Inggris: `Repository`, `Gateway`, `Scheduler`, `Clock`, `Service`.
- Hindari sinonim yang dilarang glossary (mis. "mingguan" untuk Periode Sewa, "invoice" untuk Kewajiban, "split payment" untuk Alokasi).

### Class & symbol

- Tipe domain: PascalCase Indonesia (`PerjanjianSewa`, `Kewajiban`, `Pembayaran`).
- Adapter: prefix lingkungan + istilah domain (`FileKasSewaRepository`, `LocalPengingatScheduler`, `LocalBackupFileGateway`).
- UI: suffix per peran (`HomeScreen`, `HomeViewModel`, `PenyesuaianDialog`, `PenyesuaianLabels`).
- Service: `KasSewaService` dengan marker seksi untuk orientasi.

### Folder

- Layer memakai Bahasa Inggris (`domain`, `data`, `ui`, `core`, `features`).
- Folder fitur memakai slug Indonesia sesuai domain atau istilah layar (`kewajiban`, `pembayaran`, `pengaturan`, `setup`).

---

## 6. Navigation and Development Workflow

### Entry points

1. `lib/main.dart` — titik rakit dependency dan `runApp`.
2. `lib/app.dart` — konfigurasi `MaterialApp` dan theme.
3. `lib/ui/app_shell.dart` — navigasi utama dan siklus reload tab.
4. `test/widget_test.dart` — smoke test yang menunjukkan cara merakit app dengan fake.

### Common tasks

| Tugas | Mulai dari |
| --- | --- |
| Menambah model domain | `lib/domain/models/` → port → adapter → `test/helpers/fakes.dart` → `docs/canonical-api.md` → tes. |
| Menambah logika bisnis | Marker seksi di `lib/domain/services/kassewa_service.dart`, lalu tes domain. |
| Menambah layar | `lib/ui/features/<fitur>/`; daftarkan tab di `lib/ui/core/app_tab.dart` + `app_shell.dart` bila perlu. |
| Menambah widget bersama | `lib/ui/core/widgets/`, lalu widget test di `test/ui/`. |
| Menambah adapter platform | Port di `lib/domain/services/`, implementasi di `lib/data/<kemampuan>/`, fake di `test/helpers/fakes.dart`. |
| Mengubah dokumentasi desain | `DESIGN.md` (prinsip §2, token §3, komponen §4, navigasi §5, layar & state §6, aksesibilitas §8). |
| Mencatat pekerjaan | `.scratch/<fitur>/spec.md` + issue bernomor. |

### Dependency patterns

- `main.dart` adalah satu-satunya composition root; layar menerima `KasSewaService` lewat constructor.
- UI tidak mengakses file/notifikasi langsung; semuanya lewat port domain.
- Import relatif dipakai konsisten di dalam `lib/` (mis. `../../core/tokens.dart`).

### Content statistics

| Area | File | Keterangan |
| --- | --- | --- |
| `lib/` | 44 | Termasuk `main.dart` dan `app.dart` |
| `lib/domain/` | 12 | 7 model, 1 port repo, 4 service |
| `lib/data/` | 3 | 1 per adapter |
| `lib/ui/` | 27 | 14 core (6 + 8 widget), 12 fitur, 1 shell |
| `test/` | 27 | 11 domain, 13 UI, 1 data, 1 helper, 1 smoke |
| `docs/` | 7 | Termasuk 2 di `docs/agents/` |
| `scripts/` | 5 | Semua guardrail |
| `.scratch/` | 34 | 4 fitur, masing-masing spec + issue |

Total baris Dart di `lib/` + `test/`: ± 9.182 baris.

---

## 7. Build and Output Organization

### Build configuration

- `pubspec.yaml` / `pubspec.lock` — dependensi dan versi.
- `analysis_options.yaml` — lint (`flutter_lints`).
- `android/` Gradle Kotlin DSL (`build.gradle.kts`, `settings.gradle.kts`, wrapper).
- `scripts/check.sh` dan `.github/workflows/ci.yml` mendefinisikan pipeline.

### Output

| Artefak | Lokasi | Status |
| --- | --- | --- |
| APK debug | `build/app/outputs/flutter-apk/app-debug.apk` | Generated, di-gitignore |
| Artefak Dart | `build/`, `.dart_tool/` | Generated, di-gitignore |
| APK CI | artifact `kassewa-debug-apk` di workflow | Upload dari `build-apk` |
| Widget preview | `.widget_preview/` | Generated, di-gitignore |

### Environment

- Tidak ada flavor build atau file `.env`; aplikasi offline tanpa konfigurasi rahasia.
- CI memakai Flutter `3.50.1` (`subosito/flutter-action`), dua job: `check` (guardrail penuh) dan `build-apk` (butuh `check` lulus).
- `/web/` dan `/linux/` sengaja di-gitignore; Android satu-satunya platform yang dibangun.

---

## 8. Technology-Specific Organization

### Flutter / Dart

- **Application entry:** `main.dart` sebagai composition root; `app.dart` hanya konfigurasi app.
- **Layering:** domain murni, data sebagai adapter, UI sebagai presentasi. Ini yang membuat `flutter test` bisa berjalan tanpa platform channel.
- **State management:** tanpa package state global; view model lokal per fitur (`home_view_model.dart`, `settings_view_model.dart`, `setup_view_model.dart`) + `setState`.
- **Theme & token:** `lib/ui/core/app_theme.dart`, `tokens.dart`; UI wajib memakai `material_ui`, bukan `flutter/material.dart`.
- **Localization:** belum ada `l10n`; teks UI langsung berbahasa Indonesia.
- **Assets:** hanya `assets/branding/` (ikon); belum ada deklarasi `assets:` di pubspec.
- **Testing:** `flutter_test` + fake di `test/helpers/`; widget test memakai `SemanticsHandle` dengan dispose manual (lihat `docs/flutter-gotchas.md`).
- **Platform folders:** hanya `android/` yang di-commit.
- **Tooling:** `.widget_preview/` dihasilkan oleh `flutter widget-preview` dan di-gitignore.

---

## 9. Extension and Evolution

- **Menambah fitur:** buat `lib/ui/features/<fitur>/`, tambahkan tab di `AppTab` bila perlu, taruh logika di domain (bukan di layar), dan tes di `test/ui/` + `test/domain/`.
- **Menambah kemampuan platform:** buat port di `lib/domain/services/`, adapter di `lib/data/<kemampuan>/`, fake di `test/helpers/fakes.dart`. Jangan mengimpor package platform langsung dari UI/domain.
- **Menambah model:** ikuti urutan wajib di `CODING_STANDARDS.md` (model → port → adapter → fakes → canonical API → tes).
- **Memecah service besar:** `kassewa_service.dart` memakai marker seksi; pertahankan marker saat memindahkan kode agar mudah dicari.
- **Skalabilitas UI:** widget bersama naik ke `core/widgets/` hanya ketika dipakai lebih dari satu fitur.
- **Refactoring:** dilakukan lewat issue di `.scratch/` dengan Canonical API dan Out of scope yang jelas; perubahan struktur besar dicatat sebagai ADR.

---

## 10. Structure Templates

### 10.1 Fitur UI baru

```
lib/ui/features/<fitur>/
├── <fitur>_screen.dart
├── <fitur>_view_model.dart     # bila state non-trivial
└── <dialog>.dart              # dialog khusus fitur

test/ui/
└── <fitur>_screen_test.dart
```

Langkah: daftarkan tab di `lib/ui/core/app_tab.dart`, hubungkan di `app_shell.dart`, pakai widget bersama dari `core/widgets/`, dan ikuti state matrix `DESIGN.md` §6.

### 10.2 Model domain baru

```
lib/domain/models/<model>.dart
lib/domain/repositories/kassewa_repository.dart     # tambah method port
lib/data/repositories/file_kassewa_repository.dart  # implementasi + JSON
test/helpers/fakes.dart                             # fake
docs/canonical-api.md                               # nama kanonik
test/domain/<topik>_test.dart                        # tes perilaku
```

Model non-persisten (hanya state domain/UI) cukup `lib/domain/models/` + canonical API + tes.

### 10.3 Service / adapter baru

```
lib/domain/services/<port>.dart                     # abstraksi
lib/data/<kemampuan>/<adapter>.dart                  # implementasi platform
test/helpers/fakes.dart                             # fake port
test/domain/<port>_test.dart                         # bila ada logika
```

Daftarkan di composition root `lib/main.dart`.

### 10.4 Tes baru

```
test/domain/<topik>_test.dart   # logika bisnis
test/ui/<widget>_test.dart      # widget/layar
test/data/<subjek>_test.dart    # persistensi
```

Gunakan `test/helpers/fakes.dart`; jangan membuat fake duplikat di dalam file tes bila bisa dipakai bersama.

### 10.5 Spec + issue

```
.scratch/<fitur>/
├── spec.md
└── issues/
    ├── 01-<slug>.md
    └── 02-<slug>.md
```

Setiap issue wajib memuat **Canonical API** dan **Out of scope** sebelum implementasi, plus acceptance criteria bercentang.

---

## 11. Structure Enforcement

- **Guardrail utama:** `sh scripts/check.sh` menjalankan lima pemeriksaan struktural/API (`check_no_speculative_aliases.sh`, `check_issue_template.sh`, `check_ui_imports.sh`, `check_ui_tokens.sh`), `dart format --set-exit-if-changed`, `flutter analyze --fatal-infos`, dan `flutter test`. Mode `--fast` melewati test untuk pre-commit.
- **Pre-commit:** `.githooks/pre-commit` memanggil `check.sh --fast`; aktifkan dengan `git config core.hooksPath .githooks`.
- **CI:** `.github/workflows/ci.yml` menjalankan guardrail penuh dan build APK debug. CI adalah gate utama.
- **Lint:** `analysis_options.yaml` + `flutter_lints`.
- **Dokumentasi aturan:** `AGENTS.md` (seam + guardrail), `CODING_STANDARDS.md` (judgement call), `GLOSSARY.md` (kosakata), `docs/canonical-api.md` (nama API), `DESIGN.md` (UI), `docs/flutter-gotchas.md` (versi pinned).
- **Perubahan struktur:** dicatat sebagai ADR di `docs/adr/`; pekerjaan fitur dicatat di `.scratch/`.

---

## Maintaining This Blueprint

Perbarui dokumen ini ketika:

- muncul direktori top-level baru atau folder layer baru;
- ada fitur UI baru di `lib/ui/features/` atau kemampuan adapter baru di `lib/data/`;
- seam domain berubah (port, service, atau model baru);
- guardrail baru ditambahkan ke `scripts/check.sh`;
- struktur `.scratch/` atau `docs/` berubah.

Jangan mendokumentasikan isi folder generated (`build/`, `.dart_tool/`, `.widget_preview/` kecuali keberadaannya sebagai tooling).

**Terakhir diperbarui:** 2026-12-08 (auto-detect: Flutter, non-monorepo, non-microservices).
