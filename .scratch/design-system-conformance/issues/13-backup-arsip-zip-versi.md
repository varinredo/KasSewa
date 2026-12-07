# 13: Backup arsip zip + versi

**What to build:** Ekspor satu arsip zip berisi `backup.json` + file foto, impor arsip dengan validasi versi (tolak versi lebih baru, migrasikan versi lama), dialog ringkasan, dan refresh semua tab setelah restore.

**Blocked by:** 09, 12.

**Status:** ready-for-agent

- [ ] Ekspor menghasilkan satu arsip zip berisi `backup.json` + file foto (`SCR-46`).
- [ ] Impor memilih arsip, memvalidasi isi, dan menampilkan ringkasan versi/jumlah/foto sebelum replace-all (`SCR-52`).
- [ ] Versi lebih baru ditolak dengan pesan yang menyebut versinya; versi lama dimigrasikan (`SCR-46`).
- [ ] Konfirmasi memakai `Seluruh data saat ini akan diganti.` dan aksi destruktif.
- [ ] Setelah impor: semua tab refresh + SnackBar `Backup versi X dipulihkan.` (`SCR-47`).
- [ ] Backup tanpa foto atau tanpa Servis tetap bisa dipulihkan.
- [ ] Test round-trip dan versi tidak dikenal.

## Canonical API
- Model: `BackupData` (existing; foto dirujuk lewat `buktiFoto`).
- Repository: `ambilBackup`, `gantiSemuaData` (existing).
- Service: `eksporBackup`, `imporBackup` (existing; validasi versi ditambahkan).
- Gateway: `BackupFileGateway.pilihFileBackup()` dan `simpanBackup(BackupData)` (existing; adapter menangani zip).

## Out of scope
- Cloud atau merge-mode import.
- Kompresi foto (ticket 02).
