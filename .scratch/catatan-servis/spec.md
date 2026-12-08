# Catatan Servis — Riwayat Perawatan Mobil + Tautan ke Kewajiban

Status: wontfix

> Superseded by `.scratch/design-system-conformance` (DESIGN.md). Arah 1:N tanpa sinkronisasi diganti 1:1 dengan sinkronisasi.

## Problem Statement

Pemilik aplikasi kadang harus membayar servis/perbaikan mobil, dan biayanya bisa lebih besar dari satu Periode Sewa sehingga dibebankan ke beberapa Kewajiban sekaligus. Saat ini "servis" hanya bisa dicatat sebagai alasan bebas pada Penyesuaian: tidak ada riwayat servis, tidak terlihat total biaya satu kejadian servis, berapa yang sudah dibebankan ke sewa, berapa sisanya, dan Penyesuaian mana yang berasal dari servis yang sama. Akibatnya pencatatan dobel dan sulit diaudit.

## Solution

Tambahkan **Catatan Servis**: log perawatan mobil yang berdiri sendiri (layar daftar + detail, diakses dari baris aksi Beranda), berisi tanggal, uraian, jenis terstruktur, biaya, bengkel/odometer/catatan/bukti foto opsional. Satu Catatan Servis dapat menautkan banyak **Penyesuaian** ke **Kewajiban** berbeda (default Potongan, Biaya Tambahan bisa dipilih), dengan tampilan biaya / teralokasi / sisa. Penyesuaian tetap menjadi satu-satunya sumber kebenaran finansial: edit Catatan Servis tidak menyinkronkan nominal, hapus Catatan Servis hanya melepas tautan (tidak pernah menghapus Penyesuaian).

## User Stories

1. As a pemilik aplikasi, I want to open Riwayat Servis from Beranda, so that I can reach the service log without hunting through Kewajiban.
2. As a pemilik aplikasi, I want to create a Catatan Servis with date, description, cost, and required jenis, so that every service event is recorded consistently.
3. As a pemilik aplikasi, I want jenis to be a fixed structured list (oli, ban, rem, ac, mesin, kelistrikan, bodi, lainnya), so that records stay consistent and can be filtered later.
4. As a pemilik aplikasi, I want to optionally record bengkel, odometer, notes, and photo proof, so that the service history is useful for maintenance decisions.
5. As a pemilik aplikasi, I want a service record to stand alone without any Kewajiban, so that I can log maintenance even when it is not charged to rent.
6. As a pemilik aplikasi, I want a list of service records newest first with date, jenis, description, cost, and a remaining badge, so that I can scan history quickly.
7. As a pemilik aplikasi, I want to tap a record and see all its fields plus linked Penyesuaian, so that I understand one service event in one place.
8. As a pemilik aplikasi, I want to edit a Catatan Servis, so that I can fix mistakes in the log.
9. As a pemilik aplikasi, I want to delete a Catatan Servis, so that mistaken entries can be removed.
10. As a pemilik aplikasi, I want to link a Catatan Servis to a Kewajiban by creating a Penyesuaian, so that the service cost can reduce or increase the rent due.
11. As a pemilik aplikasi, I want one Catatan Servis to create multiple Penyesuaian across different Kewajiban, so that a cost larger than one rent period can be spread over several periods.
12. As a pemilik aplikasi, I want each linked Penyesuaian to have its own nominal portion, so that I decide how much is charged to each period.
13. As a pemilik aplikasi, I want the default linked Penyesuaian type to be Potongan, so that the common case (service reduces rent) takes no extra taps.
14. As a pemilik aplikasi, I want to choose Biaya Tambahan instead, so that costs I advance can be charged back.
15. As a pemilik aplikasi, I want to see biaya, teralokasi, and sisa for each service record, so that I know how much is not yet charged.
16. As a pemilik aplikasi, I want a "bagikan sisa ke periode berikutnya" helper, so that spreading a large cost is fast.
17. As a pemilik aplikasi, I want sisa to stay visible and never auto-carry, so that nothing is charged silently.
18. As a pemilik aplikasi, I want a mismatch warning when the sum of linked portions differs from biaya, so that I notice incomplete or excessive charging.
19. As a pemilik aplikasi, I want an explicit "sesuaikan porsi" action, so that I can align linked Penyesuaian with the service cost deliberately.
20. As a pemilik aplikasi, I want editing the service record to leave linked Penyesuaian amounts untouched, so that my rent dues never change behind my back.
21. As a pemilik aplikasi, I want to unlink a Penyesuaian from a Catatan Servis without deleting it, so that the financial record stays intact.
22. As a pemilik aplikasi, I want deleting a Catatan Servis to keep linked Penyesuaian and only unlink them after confirmation, so that no financial data is lost as a side effect.
23. As a pemilik aplikasi, I want the confirmation to say how many Penyesuaian will be unlinked, so that I know the impact before deleting.
24. As a pemilik aplikasi, I want deleting a Penyesuaian to leave the Catatan Servis intact, so that the maintenance log survives financial corrections.
25. As a pemilik aplikasi, I want Kewajiban totals and status to recalculate after linked Penyesuaian changes, so that rent balances stay consistent.
26. As a pemilik aplikasi, I want service records included in backup export and restore, so that history survives a device move.
27. As a pemilik aplikasi, I want restoring an older backup without service records to still work, so that existing backups are not broken.
28. As a pemilik aplikasi, I want loading, empty, and error-retry states on the service screens, so that I always know what is happening.
29. As a pemilik aplikasi, I want IDR formatting and validation (positive cost, required date/jenis/description), so that records stay reliable and readable.
30. As a pemilik aplikasi, I want the same accessibility standards (48dp touch targets, scalable text), so that the new screens match the rest of the app.
31. As a pemilik aplikasi, I want service records to remain visible after the Perjanjian Sewa is deactivated, so that car history is not lost with the agreement.

## Implementation Decisions

- **Domain model**: new `CatatanServis` with `id`, `tanggalServis`, `uraian`, `jenis` (`JenisServis`), `biaya`, `bengkel?`, `odometerKm?`, `catatan?`, `buktiFoto` (list, default empty). `JenisServis` is a flat enum: `oli`, `ban`, `rem`, `ac`, `mesin`, `kelistrikan`, `bodi`, `lainnya`. `uraian` remains free text for specifics.
- **Scoping**: Catatan Servis is global (not tied to a Perjanjian Sewa), so history survives agreement deactivation. Only the Penyesuaian link is tied to a Kewajiban.
- **Link model**: `Penyesuaian` gains a nullable `catatanServisId`. One Catatan Servis → many Penyesuaian; each Penyesuaian still belongs to exactly one Kewajiban. No join entity.
- **Financial source of truth**: Penyesuaian remains the only record that changes Kewajiban totals. Catatan Servis never mutates rent dues directly.
- **Soft invariant**: UI computes `teralokasi = Σ nominal Penyesuaian tertaut` and `sisa = biaya − teralokasi`. Nothing is hard-blocked; a warning is shown when `sisa != 0` (including negative = over-allocated). `sisa` is informational and never auto-carried to another period.
- **Default portion**: when linking, the portion defaults to `min(sisa servis, sisa Kewajiban)`; the user can override. Default type is `potongan`; `biayaTambahan` is selectable.
- **No auto-sync**: editing `biaya`/`uraian` on a Catatan Servis does not change linked Penyesuaian. "Sesuaikan porsi" is an explicit action that proposes new portions and saves them only after confirmation.
- **Unlink semantics**: `lepasTautanPenyesuaian` sets `catatanServisId = null` and keeps the Penyesuaian. Deleting a Catatan Servis unlinks all its Penyesuaian after a confirmation that states how many will be unlinked. Deleting a Penyesuaian never touches the Catatan Servis. No cascade delete.
- **Repository port**: add `ambilCatatanServis()` (all records), `simpanCatatanServis(CatatanServis)`, `hapusCatatanServis(String)`. Existing Penyesuaian methods stay unchanged.
- **Service API**: add `ambilRiwayatServis()`, `tambahCatatanServis(...)`, `editCatatanServis({first/id, ...})`, `hapusCatatanServis({first/id})`, `lepasTautanPenyesuaian({first/id})`; extend `tambahPenyesuaian(...)` with optional `catatanServisId` (linking happens through Penyesuaian creation).
- **Persistence**: file repository stores a top-level `catatanServis` list; Penyesuaian JSON gains optional `catatanServisId` (absent key → null).
- **Backup**: `BackupData` gains an optional `catatanServis` key; absent key reads as an empty list (no version bump, backward compatible). Export includes it; import remains replace-all. Bukti Foto referenced by Catatan Servis are included in the exported photo set.
- **Navigation**: `OutlinedButton` "Riwayat Servis" in the Beranda action row, next to Riwayat Kewajiban and Riwayat Pembayaran. No new tab.
- **Screens**: `RiwayatServisScreen` (list newest first, remaining badge, FAB add, empty/error states) → `DetailCatatanServisScreen` (all fields, linked Penyesuaian with unlink, edit/delete, "Tautkan ke Kewajiban", "Bagikan sisa", mismatch banner) → `CatatanServisFormScreen` (create/edit). Linking uses a dialog that picks a Kewajiban and fills portion/type/date/note.
- **Formatting/validation**: IDR whole amounts via the existing formatter; require `tanggalServis`, non-empty `uraian`, `jenis`, and `biaya > 0`; portion must be `> 0`; `odometerKm` optional and non-negative.
- **State handling**: follow the existing state matrix (`LoadingView`, `EmptyState`, `ErrorRetry`, SnackBar) and accessibility rules (48dp targets, text scaling).

## Testing Decisions

- **What makes a good test**: assert observable behavior through the public service/repository interface (records saved, links created, unlink results, computed sisa, Kewajiban totals recalculated, backup round-trip). Do not assert private helpers or widget internals.
- **Primary seam (one)**: `KasSewaService` against `InMemoryKasSewaRepository` + `FakeClock` from `test/helpers/fakes.dart`. All service-level behavior for this feature is tested there.
- **Secondary seams (existing, thin)**: file repository persistence/backup round-trip (`test/data/file_kassewa_repository_test.dart`) and widget tests for the new screens against a fake service/repository, following `test/ui/kewajiban_list_screen_test.dart` and `test/ui/payment_screen_test.dart`.
- **Modules/behaviors to test**:
  - Create/edit/delete Catatan Servis, including validation and jenis enum round-trip.
  - Link 1:N across multiple Kewajiban, portion defaults, Potongan and Biaya Tambahan.
  - `teralokasi`/`sisa` computation and mismatch detection.
  - Edit does not mutate linked Penyesuaian; explicit "sesuaikan porsi" does.
  - Unlink keeps Penyesuaian; delete Catatan Servis unlinks without deleting; delete Penyesuaian keeps Catatan Servis.
  - Kewajiban totals/status recalculated after linked Penyesuaian changes.
  - Backup export/import round-trip, including a legacy backup without `catatanServis`.
  - UI: empty state, list rendering, detail with linked items, mismatch banner, form validation.

## Out of Scope

- Automatic synchronization between Catatan Servis and linked Penyesuaian amounts.
- Cascade deletion of Penyesuaian when a Catatan Servis is deleted.
- Hard enforcement that `Σ porsi == biaya`.
- Multi-car/fleet management or per-agreement scoping of service records.
- Two-level service taxonomy or user-defined jenis.
- Odometer-based next-service prediction or service reminders/notifications.
- Attaching a Catatan Servis to a Pembayaran.
- Riwayat Servis access from the setup state (no agreement yet).
- PDF/report export of service history.
- Merge-mode backup import.

## Further Notes

- `Catatan Servis` is already recorded in `GLOSSARY.md`; keep using that vocabulary (avoid "Perbaikan"/"maintenance").
- Candidate ADR (not created): "Penyesuaian remains the single financial source of truth; Catatan Servis links 1:N with soft invariants, no auto-sync, no cascade." Meets the bar of hard-to-reverse and surprising-without-context.
