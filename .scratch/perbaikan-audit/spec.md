# Perbaikan audit: ketahanan data, pengingat, dan Bukti Foto

Status: ready-for-agent

## Problem Statement

The app keeps the entire lease ledger — Perjanjian Sewa, Kewajiban, Pembayaran, Alokasi, Penyesuaian, Catatan Servis, and Bukti Foto — in one JSON file that is rewritten on every change. The current store deletes the real file before renaming the new one, keeps no recovery copy, and does not serialize writes. A crash during a save, two overlapping saves, or a bad backup import can lose or corrupt the whole ledger.

The due-date reminder is only scheduled when the app is opened on the due date before the reminder hour, so in normal use it usually never fires. Removing a Bukti Foto deletes the file immediately, so cancelling an edit leaves a saved record pointing at a missing file; deleted records and cancelled forms leave files behind forever. The Tagihan screen reads the whole file once per Periode Sewa, and the dashboard rewrites the file on every visit, so the app gets slower and riskier as the lease grows. The owner cannot trust the ledger to survive normal phone use.

## Solution

Make the file store crash-safe and serialized, validate imports before they touch current data and keep an automatic safety copy, defer Bukti Foto deletion until a save succeeds and sweep unreferenced files at startup, schedule a reminder for the next Jatuh Tempo without requiring the app to be opened that day, and remove per-Periode file reads and no-op writes. No new dependency, no new layer, and no schema change.

## User Stories

1. As the app owner, I want a save interrupted by a crash to leave my previous data file intact, so that I do not lose the ledger.
2. As the app owner, I want the app to fall back to the last good copy of the data file, so that a corrupted write does not wipe my history.
3. As the app owner, I want a missing main file with a valid backup copy to recover instead of showing onboarding, so that a lost file does not look like a new install.
4. As the app owner, I want an unreadable data file to show a clear error instead of silently starting empty, so that I do not overwrite recoverable data.
5. As the app owner, I want overlapping saves to be serialized, so that a background sync cannot erase a Pembayaran I just recorded.
6. As the app owner, I want a save that changes nothing to skip the disk write, so that the app does not rewrite the ledger on every screen visit.
7. As the app owner, I want import to validate every section before replacing data, so that a bad backup cannot break a screen permanently.
8. As the app owner, I want import to reject bad reminder settings before replacing data, so that a bad backup cannot leave the app half-restored.
9. As the app owner, I want import to keep an automatic safety copy of my current data, so that I can undo a wrong import.
10. As the app owner, I want import to recalculate all Kewajiban totals and statuses, so that the restored ledger is internally consistent.
11. As the app owner, I want an import error to name the bad section, so that I can fix the backup.
12. As the app owner, I want removing a Bukti Foto in an edit form to keep the file until I save, so that cancelling does not break the saved record.
13. As the app owner, I want cancelling an edit to leave the original Pembayaran and its photos untouched, so that I can back out safely.
14. As the app owner, I want deleted records and cancelled forms to leave no unreferenced photo files, so that storage does not grow forever.
15. As the app owner, I want the cleanup to remove only files that no record references, so that it never deletes a photo I still need.
16. As the app owner, I want the Tagihan tab to load adjustments in one pass, so that it stays fast with 100+ Periode Sewa.
17. As the app owner, I want routine dashboard and Tagihan reads not to rewrite the data file, so that browsing is fast and safe.
18. As the app owner, I want a reminder for the next Jatuh Tempo to be scheduled before that day, so that it fires even if I do not open the app on the due date.
19. As the app owner, I want only unpaid Kewajiban on an active Perjanjian Sewa to be scheduled, so that paid or inactive periods do not notify.
20. As the app owner, I want turning reminders off to cancel everything already scheduled, so that no stale notification arrives.
21. As the app owner, I want changing the reminder time to reschedule the next Jatuh Tempo, so that the new time takes effect.
22. As the app owner, I want a tariff change to store consistent principal, total, remaining, and status, so that a crash mid-change never shows a wrong amount due.
23. As the app owner, I want an Alokasi to a missing or foreign Kewajiban to be rejected, so that money never disappears into an unknown bill.
24. As the app owner, I want a malformed allocation ID not to create dozens of empty Periode Sewa, so that my ledger stays clean.
25. As the app owner, I want choosing a backup file not to write photos yet, so that cancelling the confirmation leaves no files.
26. As the app owner, I want importing the same backup twice to reuse identical photos, so that my storage does not fill with duplicates.
27. As the app owner, I want only photos referenced by the backup to be restored, so that unrelated zip entries are ignored.
28. As the app owner, I want an import to be reported as successful only after the data is actually committed, so that I do not retry and duplicate work.
29. As the developer, I want the file repository tests to cover corruption recovery and concurrent saves, so that the data-safety guarantees cannot regress.
30. As the developer, I want the reminder tests to cover future due dates and the projected next period, so that the new scheduling behavior is locked in.
31. As the developer, I want DESIGN.md SCR-58 updated to match the new reminder behavior, so that the design document and the app agree.
32. As the developer, I want the canonical API doc updated for the new gateway members and validation call, so that there is still one name per concept.
33. As the app owner, I want existing Pembayaran, Servis, and Pengaturan flows to keep working, so that the fixes do not introduce new friction.

## Implementation Decisions

### File store safety

- **Atomic replace.** Every mutation writes a temp file in the same directory, flushes it, copies the current valid main file to a `.bak` sibling, then renames the temp file over the main file. The main file is never deleted first. A failed write leaves the previous main file in place and cleans up the temp file best-effort.
- **Recovery on read.** If the main file is missing or unparsable, the repository tries `.bak`. If `.bak` parses, it restores the main file from it and continues. If both fail, it throws a `FormatException` with a friendly message; it never returns an empty map for a corrupt file. A missing main file with no `.bak` is a fresh install and returns empty.
- **Serialized mutations.** The repository runs the whole read-modify-write cycle inside one critical section, not just the write. All mutations and replace-all share the same queue. Reads outside the queue only ever see a complete file because replacement is atomic.
- **No-op writes.** `KasSewaService` compares the recomputed Kewajiban fields with the stored values and skips `simpanKewajiban` when nothing changed. Opening Beranda, Tagihan, or Pengaturan no longer rewrites the file.
- **Import safety copy.** `gantiSemuaData` first writes the current payload to a fixed safety sibling (`.sebelum-impor.json`) inside the same critical section, then replaces the main file. One safety file is kept; it is overwritten on each import.
- **Consistent tariff update.** `ubahTarif` computes `totalJatuhTempo`, `sisa`, and `status` in the same copy using the same calculation as the sync, so there is no intermediate contradicting state.

### Import and backup gateway

- **Validate before replace.** Add `KasSewaService.validasiBackup(BackupData)`. It parses every section through the typed accessors (`perjanjianAktif`, `kewajiban`, `pembayaran`, `penyesuaian`, `catatanServis`, `pengaturanPengingat`) and checks the key references: every Kewajiban and Pembayaran belongs to the Perjanjian Sewa, every Penyesuaian points to an existing Kewajiban, and every Alokasi points to an existing Kewajiban. It throws a `FormatException` naming the section in Indonesian.
- **Validate before the dialog.** Pengaturan calls `validasiBackup` as soon as the file is picked, before showing `ImportBackupDialog`. A malformed backup never restores photos and never reaches replace-all.
- **Commit then sync.** `imporBackup` calls `validasiBackup`, then `gantiSemuaData`, then recalculates Kewajiban through the existing sync. Notification scheduling after the commit is best-effort: a scheduler failure does not turn a successful data import into an error.
- **Gateway split.** `BackupFileGateway.pilihFileBackup()` reads and decodes the file but writes no photo files. It returns a new `BackupSumber` value containing the parsed `BackupData` and, for a zip, the raw archive bytes. After the user confirms, a new `pulihkanFoto(BackupSumber)` writes only referenced entries, returns a `BackupData` with local paths, and leaves no files behind when it is never called. `simpanBackup` is unchanged.
- **No duplicate photos.** When restoring, an entry whose bytes exactly match an existing file in the photo folder reuses that file. A timestamp suffix is used only when the bytes differ. Unreferenced zip entries are ignored.
- **Plain JSON backups.** A `.json` backup has no archive bytes; `pulihkanFoto` returns the payload unchanged. Importing a JSON file whose photo paths point to another device is still allowed; the missing thumbnails are a known limitation of that format, not a data-loss path.

### Bukti Foto lifecycle

- **Defer deletion.** `FotoBuktiField` stops calling `hapus` when a photo is removed. It emits the new list plus the removed paths to the parent form.
- **Delete after save.** Pembayaran and Servis forms keep the removed paths and delete them through the existing photo gateway only after the service save succeeds. A cancelled or failed save deletes nothing.
- **Startup sweep.** A pure helper scans the app's photo folder and deletes files whose absolute path is not in the referenced set. The app calls it once during bootstrap, after the first successful data read and before any form can open. The referenced set comes from `BackupData.buktiFoto`, which already aggregates Pembayaran, Penyesuaian, and Catatan Servis.
- **Delete is not a domain concern.** `hapusPembayaran` and `hapusPenyesuaian` do not touch files. The next startup sweep removes their photos, keeping the domain free of file I/O.
- **Safety.** The sweep only touches the app's own photo folder, resolves absolute paths, does not follow symlinks, and runs only when the referenced set was read successfully.

### Reminders

- **Future due dates are eligible.** `eligibilitasPengingat` returns true when reminders are active, the Kewajiban is not lunas, and `Jatuh Tempo >= today` (date-only). Past-due or paid Kewajiban are cancelled.
- **One settings read per sync.** `sinkronkanPengingat` reads `PengaturanPengingat` once and uses a private eligibility check for each Kewajiban instead of calling the repository per item.
- **Projected next period.** For an active Perjanjian Sewa, the sync also builds one transient next Kewajiban — same ID, number, start/end, Jatuh Tempo, and tariff logic as the generator — and schedules it without persisting it. This gives the next due-date reminder even if the app is not opened that day. The notification payload is the same ID the real period will get, so tapping it opens the right card after the period is created.
- **Inactive lease.** If the Perjanjian Sewa is inactive, cancel all reminders and do not project a next period.
- **Initialize once.** `LocalPengingatScheduler` initializes timezone data and the notification plugin once through a memoized future; scheduling and cancellation await it. Initialization failures are logged in debug and not silently ignored.
- **Design update.** Update DESIGN.md SCR-58 and the reminder tests that currently assert due-today-only behavior. Keep inexact Android alarms; exact-alarm permission is not added.

### Scale

- **One adjustment read per sync.** `_sinkronkanKewajiban` fetches all Penyesuaian for the Perjanjian Sewa once and groups them by `kewajibanId`; it no longer reads per Kewajiban.
- **One file read in the repository.** `ambilPenyesuaianUntukPerjanjian` reads the file once and derives both the Kewajiban IDs and the Penyesuaian from the same map.
- **One adjustment read per screen load.** The Tagihan screen calls `ambilPenyesuaian()` once for the active lease and groups the result by `kewajibanId`; it does not loop over Periode Sewa.
- **Keep the read count small.** The tab remains three reads (Kewajiban, dashboard, Penyesuaian) and zero writes when nothing changed. Do not add a combined dashboard query for this change.

### Allocation and tariff validation

- **Check the target Kewajiban.** `_validasiAlokasi` receives the existing Kewajiban IDs and rejects any Alokasi whose `kewajibanId` is missing or belongs to another Perjanjian Sewa. Apply the same check in `editPembayaran`.
- **Remove ID-prefix period creation.** The allocation path no longer creates Periode Sewa from an arbitrary `kewajibanId` prefix. `_pastikanPeriodeUntukAlokasi` is removed; valid IDs are the periods that already exist.
- **Reuse the tariff calculation.** `ubahTarif` uses the shared Kewajiban calculation for `totalJatuhTempo`, `sisa`, and `status` instead of writing stale derived fields.

### Canonical API

- **Model:** add `BackupSumber` with `backup` (`BackupData`) and optional `arsip` bytes (`List<int>?`). No other model changes.
- **Repository:** signatures unchanged. `gantiSemuaData` keeps its name and gains the safety-copy behavior; `simpanKewajiban` keeps its name. Writes are skipped at the service, not through a new repository method.
- **Service:** add `validasiBackup(BackupData)`; update `eligibilitasPengingat` semantics; `imporBackup` calls validation. No aliases.
- **Gateway:** `BackupFileGateway.pilihFileBackup()` returns `BackupSumber?`; add `pulihkanFoto(BackupSumber)`; `simpanBackup` unchanged. `FotoBuktiGateway` adds `bersihkanTidakTerpakai(Set<String>)`.
- **Docs:** update `docs/canonical-api.md` for `BackupSumber`, `validasiBackup`, `pulihkanFoto`, and `bersihkanTidakTerpakai`. Update DESIGN.md SCR-58.

## Testing Decisions

- **What makes a good test:** assert observable behavior through public service, repository, or gateway interfaces. Use the happy path plus the failure path that the fix targets. Do not assert private helpers, file bytes, or widget internals. A test for a data-loss fix must fail on the old behavior.
- **Primary seam (existing):** `KasSewaService` against `InMemoryKasSewaRepository`, `FakeClock`, and `FakePengingatScheduler` from the existing test helpers. This covers import validation, allocation checks, reminder eligibility/scheduling, the no-op write contract (with a counting repository fake), and tariff consistency (with a fake that fails the second write).
- **Persistence seam (existing):** `FileKasSewaRepository` against a temporary directory, following the existing file repository test. This is the only place where the real atomic write, `.bak` recovery, safety copy, and concurrent writes are tested. No test-only hooks are added to production code.
- **UI seam (existing):** widget tests with fake gateways and a fake service. This covers photo remove/cancel/save, import cancel without photo writes, import error messages, and Tagihan rendering with a grouped adjustment load.
- **File store tests:**
  - Corrupt main file plus valid `.bak` → old data loads and the app does not show onboarding.
  - Missing main file plus valid `.bak` → data loads.
  - Corrupt main and corrupt `.bak` → `lihatDashboard` throws; the UI shows the error state, not `DashboardButuhSetup`.
  - Concurrent Pembayaran and Kewajiban saves started without awaiting → both survive.
  - Replace-all writes a readable `.sebelum-impor.json` containing the pre-import data.
  - Repeating the same sync does not call `simpanKewajiban` again (counting fake).
- **Import tests:**
  - Malformed `catatanServis` and malformed `pengaturanPengingat` are rejected before replace-all; the current data is unchanged.
  - A Kewajiban belonging to another Perjanjian Sewa, a Penyesuaian with an unknown Kewajiban, and an Alokasi with an unknown Kewajiban are rejected with the section name.
  - A valid backup replaces data, recalculates Kewajiban totals/status, and keeps the safety copy.
  - A scheduler failure after commit still reports import success.
  - A zip selection writes no photo files until `pulihkanFoto` is called; cancelling leaves the folder unchanged.
  - Importing the same zip twice does not increase the photo file count.
  - Unreferenced zip entries are not written.
- **Reminder tests:**
  - On a date before Jatuh Tempo, the scheduler receives a future schedule for the current Kewajiban.
  - The projected next Kewajiban is scheduled with the same ID and date the generator would use, and is not persisted.
  - Paid, past-due, and inactive-lease Kewajiban are not scheduled and existing schedules are cancelled.
  - Turning reminders off cancels all schedules; changing the time reschedules.
  - Update the existing test that asserts due-today-only eligibility.
- **Photo and UI tests:**
  - Removing a Bukti Foto and cancelling calls no delete; the saved record still references the original path.
  - Removing a Bukti Foto and saving deletes only the removed paths after success.
  - The startup sweep removes unreferenced files, keeps referenced files, and ignores files outside its folder.
- **Prior art:** `test/data/file_kassewa_repository_test.dart`, `test/domain/kassewa_pengingat_test.dart`, `test/domain/kassewa_pembayaran_test.dart`, `test/ui/payment_screen_test.dart`, `test/ui/settings_screen_test.dart`, and `test/ui/foto_bukti_field_test.dart`.

## Out of Scope

- Deduplicating the two JSON codecs and removing speculative aliases / extra scheduler constructor parameters (audit findings 13–14). The alias cleanup already has its own spec.
- Multi-Perjanjian Sewa, sync, accounts, encryption at rest, and Android auto-backup policy.
- iOS and desktop platform behavior.
- Exact-alarm permission and changes to notification importance.
- A visible recovery banner or history UI for `.bak`; recovery is automatic and logged.
- Recovering a file when both the main file and `.bak` are invalid; the app shows an error instead.
- Persisting the next Periode Sewa early or redesigning Tagihan to show an upcoming section.
- Changing photo compression, image formats, or the photo folder layout.
- Any audit finding not listed in this spec.

## Further Notes

- The `.bak` and `.sebelum-impor.json` files are plain JSON siblings of the main data file. The import picker can read them, and photos stay in the app photo folder, so a safety copy is restorable without a new UI.
- A true power-loss test cannot run in the suite. The tests cover recovery from a corrupt or missing main file; the no-delete-before-rename sequence is verified by code review.
- The write queue guarantees serialization inside one app process. Android does not run two instances of this app, so no cross-process lock is needed.
- The projected next-period reminder covers one future Jatuh Tempo. If the app is not opened for several weeks, later reminders are not scheduled; that is a limitation of local notifications without background work.
- Suggested implementation order: file store safety (stories 1–6), import (7–11, 25–28), Bukti Foto (12–15), reminders (18–21, 30–31), scale (6, 16–17), allocation/tariff (22–24). This keeps each change reviewable and leaves the app runnable after every step.
