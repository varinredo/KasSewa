# 10: Backup — ekspor/impor

**What to build:** Ekspor backup menghasilkan file JSON nyata dan impor backup memilih file JSON, menampilkan ringkasan, lalu mengganti seluruh data hanya setelah konfirmasi.

**Blocked by:** 09 — Pengaturan grouping & lifecycle

**Status:** done

## Canonical API
- Model: `BackupData` (yang sudah ada).
- Repository: `ambilBackup`, `gantiSemuaData` (yang sudah ada).
- Service: `eksporBackup`, `imporBackup` (yang sudah ada).
- Gateway: `BackupFileGateway` dengan `pilihFileBackup()` dan `simpanBackup(BackupData)` (rename prefactor sudah diterapkan).

## Acceptance criteria

- [x] `Ekspor Backup` menyimpan file JSON dengan nama bertanggal dan menampilkan konfirmasi sukses.
- [x] `Impor Backup` membuka file picker JSON; file tidak valid menampilkan error ramah tanpa mengubah data.
- [x] File valid menampilkan ringkasan (versi dan jumlah data) sebelum konfirmasi replace-all.
- [x] Konfirmasi impor mengganti seluruh data dan menyegarkan Beranda serta tab lain.
- [x] Gateway memakai `simpanBackup` tanpa alias `bagikanBackup`; canonical API diperbarui.
- [x] Widget test memakai fake gateway untuk ekspor, impor, dan konfirmasi.
- [x] Tidak ada file picker nyata di widget test.

## Comments

- 2026-12-07: Implementasi selesai di `0857483`. SettingsScreen memakai BackupFileGateway (injeksi multi-alias), ekspor memanggil simpanBackup, impor parse+ringkasan+konfirmasi replace-all, adapter platform LocalBackupFileGateway memakai file_picker. `sh scripts/check.sh` lulus (format, analyze, full test).
- 2026-12-07: Perbaikan review di `7d294e7` (SnackBar sukses ikon+AppMotion, konfirmasi impor error-styled).
