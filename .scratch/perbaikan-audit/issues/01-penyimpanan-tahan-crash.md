# 01: Penyimpanan data tahan crash dan serialisasi tulis

**What to build:** The app owner can trust that an interrupted save leaves the previous data intact, that a corrupt data file recovers from the last good copy, and that two saves happening at the same time keep both records. A fully unreadable file shows the normal error state instead of looking like a fresh install.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] The main data file is replaced atomically: write a temp file in the same directory, flush it, copy the current valid file to a `.bak` sibling, then rename the temp file over the main file. The main file is never deleted before the rename.
- [x] On read, a missing or unparsable main file falls back to `.bak`. If `.bak` parses, the main file is restored from it and the app continues.
- [x] If both the main file and `.bak` are unreadable, the read throws a friendly error and the UI shows its error state, not the onboarding/setup screen.
- [x] A missing main file with no `.bak` is treated as a fresh install and returns empty data.
- [x] The whole read-modify-write cycle of every mutation, including replace-all, runs inside one serialized queue. Reads outside the queue never see a partially written file.
- [x] Tests against a real temporary directory cover: corrupt main plus valid `.bak`; missing main plus valid `.bak`; corrupt main plus corrupt `.bak`; concurrent Pembayaran and Kewajiban saves started without awaiting, with both records present afterwards.
- [x] `sh scripts/check.sh` passes.

## Canonical API
- Model: `BackupData` payload unchanged; no schema change.
- Repository: `KasSewaRepository` signatures unchanged. `FileKasSewaRepository` gains atomic replace, `.bak` recovery, and a serialized mutation queue internally.
- Service: `KasSewaService` signatures unchanged.

## Out of scope
- Import validation and the pre-import safety copy (ticket 02).
- Bukti Foto lifecycle and cleanup (ticket 04).
- Reminder scheduling (ticket 05).
- Skipping no-op writes (ticket 06).
- Tariff and allocation correctness (tickets 07–08).
- JSON codec deduplication, alias removal, encryption, and cross-process locking.
- A visible recovery banner or recovery history UI.

## Comments
- 1907dc6 implement perbaikan audit
