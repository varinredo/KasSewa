# 02: Komponen bersama §4

**What to build:** Pustaka komponen bersama yang dipakai semua layar: primitif uang/status/kartu/field/progress/foto dan komponen feedback. Setiap komponen punya state default, empty/error, dan disabled sesuai `CMP-15`, beserta test-nya.

**Blocked by:** 01.

**Status:** done

- [x] `MoneyText` (label konteks), `StatusChip` (Semantics status), `SectionCard`, `StatTile`, `MoneyField` (9 digit), `DateField`, `TimeField`, `FilterChip`, `ProgressBar`, `ProgressRing`, dan `FotoBuktiField`.
- [x] `EmptyState`, `ErrorRetry`, `ConfirmDialog`, `InlineError`, dan `SuccessSnackBar` sesuai kontrak §4.2.
- [x] `FotoBuktiField` memakai kamera/galeri, resize 1600 px, JPEG 80, strip EXIF, maks 3, dengan label aksesibilitas `Tambah foto`/`Hapus foto N`.
- [x] Setiap komponen baru punya widget test untuk default, empty/error, dan disabled.
- [x] Tidak ada komponen yang membungkus Material hanya untuk mengganti style (`CMP-16`).

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Out of scope
- Merakit komponen menjadi layar.
- Perubahan tema (ticket 01).

## Comments

`c5e1d33`: Komponen bersama §4 (primitif uang/status/kartu/field/progress/foto dan feedback) dengan widget test default, empty/error, dan disabled.
