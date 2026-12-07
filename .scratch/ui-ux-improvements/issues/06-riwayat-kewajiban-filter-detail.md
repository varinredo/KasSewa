# 06: Riwayat Kewajiban — filter & detail

**What to build:** Riwayat **Kewajiban** dengan filter status, kartu yang mudah dipindai, dan detail **Penyesuaian** yang bisa dibuka-tutup.

**Blocked by:** 01 — Fondasi UI

**Status:** done

## Canonical API
- Model: `Kewajiban`, `Penyesuaian` (yang sudah ada).
- Repository: `ambilKewajibanUntukPerjanjian`, `ambilPenyesuaianUntukKewajiban` (yang sudah ada).
- Service: `ambilKewajiban`, `ambilPenyesuaian` (yang sudah ada).

## Acceptance criteria

- [x] Filter chips `Semua`, `Belum Lunas`, `Lunas` menyaring daftar dengan benar.
- [x] Kartu menampilkan nomor periode, rentang tanggal, jatuh tempo, nominal, sisa, dan status teks.
- [x] Detail expandable menampilkan daftar **Penyesuaian** beserta tipe, nominal, dan alasan.
- [x] **Kewajiban** tanpa penyesuaian tetap bisa dibuka tanpa error.
- [x] Empty state dan error state memakai komponen bersama.
- [x] Widget test mencakup filter dan expand/collapse.

## Comments

- 2026-12-07: Implementasi selesai. Filter chips, expandable detail dengan daftar Penyesuaian, EmptyState/ErrorRetry bersama. `sh scripts/check.sh` lulus. Commit `7647ba4`.
- 2026-12-07: Perbaikan review di `ab5d26c` (filtered empty memakai EmptyState, AppMotion, SnackBar ikon/durasi, validasi dialog). `sh scripts/check.sh` lulus.
