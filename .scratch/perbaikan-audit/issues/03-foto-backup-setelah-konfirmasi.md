# 03: Foto backup ditulis hanya setelah konfirmasi impor

**What to build:** The app owner can pick a zip backup, see the summary, and cancel without leaving photo files behind. Confirming restores only the photos the backup actually references, and importing the same backup twice reuses identical files instead of duplicating them.

**Blocked by:** 02 — Impor memvalidasi seluruh payload dan menyimpan salinan aman.

**Status:** ready-for-agent

- [x] `BackupFileGateway.pilihFileBackup()` reads and decodes the file but writes no photo files. It returns a new `BackupSumber` containing the parsed `BackupData` and, for a zip, the raw archive bytes.
- [x] Add `BackupFileGateway.pulihkanFoto(BackupSumber)`. It writes only entries referenced by `buktiFoto`, returns a `BackupData` whose references are local paths, and is called only after the user confirms the import.
- [x] The Pengaturan flow is: pick → validate → show `ImportBackupDialog` → on confirm restore photos → `imporBackup`. Cancelling or failing validation writes no files.
- [x] When a photo entry's bytes exactly match an existing file in the photo folder, the existing file is reused. A timestamp suffix is used only when the bytes differ.
- [x] Zip entries that are not referenced by the backup are ignored.
- [x] A `.json` backup has no archive bytes; `pulihkanFoto` returns the payload unchanged.
- [x] Tests cover: picking a zip writes nothing; cancelling writes nothing; confirming writes only referenced photos; importing the same zip twice does not increase the photo file count; a `.json` backup still imports.
- [x] `docs/canonical-api.md` is updated for `BackupSumber` and `pulihkanFoto`. `sh scripts/check.sh` passes.

## Canonical API
- Model: add `BackupSumber` with `backup` (`BackupData`) and optional `arsip` bytes (`List<int>?`).
- Repository: unchanged. `gantiSemuaData` still receives a `BackupData` with local photo paths.
- Service: `validasiBackup(BackupData)` and `imporBackup(BackupData)` from ticket 02; no new service methods.
- Gateway: `BackupFileGateway.pilihFileBackup()` returns `BackupSumber?`; add `pulihkanFoto(BackupSumber)`; `simpanBackup(BackupData)` unchanged.

## Out of scope
- Removing a Bukti Foto in a form and the startup sweep (ticket 04).
- Reminder scheduling (ticket 05).
- Import validation and the safety copy (ticket 02, already done).
- New image formats, compression changes, or photo folder layout changes.
- Importing `.json` files whose absolute photo paths point to another device; that remains allowed with missing thumbnails as a known limitation.

## Comments
- 1907dc6 implement perbaikan audit
