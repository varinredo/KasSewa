# 06: Riwayat Kewajiban — filter & detail

**What to build:** Riwayat **Kewajiban** dengan filter status, kartu yang mudah dipindai, dan detail **Penyesuaian** yang bisa dibuka-tutup.

**Blocked by:** 01 — Fondasi UI

**Status:** ready-for-agent

## Canonical API
- Model: `Kewajiban`, `Penyesuaian` (yang sudah ada).
- Repository: `ambilKewajibanUntukPerjanjian`, `ambilPenyesuaianUntukKewajiban` (yang sudah ada).
- Service: `ambilKewajiban`, `ambilPenyesuaian` (yang sudah ada).

## Acceptance criteria

- [ ] Filter chips `Semua`, `Belum Lunas`, `Lunas` menyaring daftar dengan benar.
- [ ] Kartu menampilkan nomor periode, rentang tanggal, jatuh tempo, nominal, sisa, dan status teks.
- [ ] Detail expandable menampilkan daftar **Penyesuaian** beserta tipe, nominal, dan alasan.
- [ ] **Kewajiban** tanpa penyesuaian tetap bisa dibuka tanpa error.
- [ ] Empty state dan error state memakai komponen bersama.
- [ ] Widget test mencakup filter dan expand/collapse.
