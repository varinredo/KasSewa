# 09: Pengaturan — grouping & lifecycle Perjanjian Sewa

**What to build:** Pengaturan dikelompokkan per section, menampilkan status **Perjanjian Sewa** aktif/nonaktif, form ubah tarif yang tervalidasi, dan aksi nonaktifkan dengan konfirmasi.

**Blocked by:** 01 — Fondasi UI; 03 — Perjanjian Sewa Nonaktif

**Status:** ready-for-agent

## Canonical API
- Model: `PerjanjianSewa`, `DashboardNonaktif` (yang sudah ada setelah 03).
- Repository: `ambilPerjanjianAktif`, `simpanPerjanjian` (yang sudah ada).
- Service: `lihatDashboard`, `ubahTarif`, `nonaktifkanPerjanjianSewa` (yang sudah ada).

## Acceptance criteria

- [ ] Pengaturan memakai section; section Perjanjian berisi status, tanggal mulai, tanggal berakhir (jika ada), dan tarif.
- [ ] `Ubah Tarif` memakai date picker + `MoneyField` dan menolak tanggal sebelum tanggal mulai.
- [ ] `Nonaktifkan Perjanjian` memakai date picker + dialog konfirmasi.
- [ ] Saat **Perjanjian Sewa Nonaktif**, status dan tanggal berakhir tampil, sedangkan `Ubah Tarif`/`Nonaktifkan` disabled.
- [ ] Setelah ubah tarif/nonaktif, layar dan Beranda memuat data terbaru.
- [ ] Error tampil inline atau SnackBar yang ramah.
- [ ] Widget test mencakup ubah tarif, nonaktif dengan konfirmasi, dan state nonaktif.
