# 02: Impor memvalidasi seluruh payload dan menyimpan salinan aman

**What to build:** The app owner can import a backup without risking the current ledger. A bad backup fails before anything is replaced and names the bad section; a valid backup replaces the data, recalculates every Kewajiban, and leaves an automatic safety copy of the data that existed before the import.

**Blocked by:** 01 — Penyimpanan data tahan crash dan serialisasi tulis.

**Status:** ready-for-agent

- [x] `KasSewaService.validasiBackup(BackupData)` parses every section through its typed accessor: `perjanjianAktif`, `kewajiban`, `pembayaran`, `penyesuaian`, `catatanServis`, and `pengaturanPengingat`.
- [x] Validation checks key references: every Kewajiban and Pembayaran belongs to the Perjanjian Sewa, every Penyesuaian points to an existing Kewajiban, and every Alokasi points to an existing Kewajiban. Failures throw a `FormatException` naming the section in Indonesian.
- [x] Pengaturan calls `validasiBackup` as soon as a backup is picked, before showing the import confirmation dialog. An invalid payload never reaches replace-all.
- [x] `gantiSemuaData` writes the current data to a `.sebelum-impor.json` sibling before replacing it, when current data exists. The safety copy is a valid backup that the import picker can read.
- [x] `imporBackup` validates first, replaces the data, and recalculates Kewajiban through the existing sync. A failure to schedule reminders after the commit is best-effort and does not turn the import into an error.
- [x] A backup with malformed `catatanServis` or `pengaturanPengingat` leaves the current data unchanged.
- [x] A valid backup replaces the data, recalculates totals and statuses, and keeps the safety copy.
- [x] `sh scripts/check.sh` passes.

## Canonical API
- Model: `BackupData` and its typed accessors unchanged; no new model.
- Repository: `KasSewaRepository.ambilBackup()` and `gantiSemuaData(BackupData)` keep their signatures. The safety copy is internal to the repository.
- Service: add `validasiBackup(BackupData)`. `imporBackup(BackupData)` keeps its signature and calls validation first; post-commit reminder sync is best-effort.

## Out of scope
- Deferring photo restore until after confirmation and photo deduplication (ticket 03).
- Bukti Foto removal and the startup sweep (ticket 04).
- Reminder scheduling behavior (ticket 05).
- File store crash safety and serialization (ticket 01, already done).
- A new backup format or version bump.
- A restore UI for `.sebelum-impor.json`.
- JSON codec deduplication and alias removal.

## Comments
- 1907dc6 implement perbaikan audit
