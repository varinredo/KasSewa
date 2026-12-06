# 10: Backup — ekspor/impor

**What to build:** Ekspor backup menghasilkan file JSON nyata dan impor backup memilih file JSON, menampilkan ringkasan, lalu mengganti seluruh data hanya setelah konfirmasi.

**Blocked by:** 09 — Pengaturan grouping & lifecycle

**Status:** ready-for-agent

## Canonical API
- Model: `BackupData` (yang sudah ada).
- Repository: `ambilBackup`, `gantiSemuaData` (yang sudah ada).
- Service: `eksporBackup`, `imporBackup` (yang sudah ada).
- Gateway: `BackupFileGateway` dengan `pilihFileBackup()` dan `simpanBackup(BackupData)` (rename prefactor sudah diterapkan).

## Acceptance criteria

- [ ] `Ekspor Backup` menyimpan file JSON dengan nama bertanggal dan menampilkan konfirmasi sukses.
- [ ] `Impor Backup` membuka file picker JSON; file tidak valid menampilkan error ramah tanpa mengubah data.
- [ ] File valid menampilkan ringkasan (versi dan jumlah data) sebelum konfirmasi replace-all.
- [ ] Konfirmasi impor mengganti seluruh data dan menyegarkan Beranda serta tab lain.
- [ ] Gateway memakai `simpanBackup` tanpa alias `bagikanBackup`; canonical API diperbarui.
- [ ] Widget test memakai fake gateway untuk ekspor, impor, dan konfirmasi.
- [ ] Tidak ada file picker nyata di widget test.
