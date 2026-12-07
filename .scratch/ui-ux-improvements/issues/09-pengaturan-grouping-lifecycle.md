# 09: Pengaturan — grouping & lifecycle Perjanjian Sewa

**What to build:** Pengaturan dikelompokkan per section, menampilkan status **Perjanjian Sewa** aktif/nonaktif, form ubah tarif yang tervalidasi, dan aksi nonaktifkan dengan konfirmasi.

**Blocked by:** 01 — Fondasi UI; 03 — Perjanjian Sewa Nonaktif

**Status:** done

## Canonical API
- Model: `PerjanjianSewa`, `DashboardNonaktif` (yang sudah ada setelah 03).
- Repository: `ambilPerjanjianAktif`, `simpanPerjanjian` (yang sudah ada).
- Service: `lihatDashboard`, `ubahTarif`, `nonaktifkanPerjanjianSewa` (yang sudah ada).

## Acceptance criteria

- [x] Pengaturan memakai section; section Perjanjian berisi status, tanggal mulai, tanggal berakhir (jika ada), dan tarif.
- [x] `Ubah Tarif` memakai date picker + `MoneyField` dan menolak tanggal sebelum tanggal mulai.
- [x] `Nonaktifkan Perjanjian` memakai date picker + dialog konfirmasi.
- [x] Saat **Perjanjian Sewa Nonaktif**, status dan tanggal berakhir tampil, sedangkan `Ubah Tarif`/`Nonaktifkan` disabled.
- [x] Setelah ubah tarif/nonaktif, layar dan Beranda memuat data terbaru.
- [x] Error tampil inline atau SnackBar yang ramah.
- [x] Widget test mencakup ubah tarif, nonaktif dengan konfirmasi, dan state nonaktif.

## Comments

- 2026-12-07: Implementasi selesai di `5c54da4`. `sh scripts/check.sh` lulus (format, analyze, full test). SettingsViewModel + UbahTarifDialog; section Perjanjian/Pengingat/Data; state nonaktif disabled; date picker + konfirmasi.

- 2026-12-07: Perbaikan review di `6271ad5` (error inline reload, token spacing, validasi tarif dialog, hapus getter spekulatif, pesan load ramah).
