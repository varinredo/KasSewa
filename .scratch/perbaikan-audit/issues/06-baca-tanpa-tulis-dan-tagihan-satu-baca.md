# 06: Baca ledger tidak menulis ulang dan Tagihan memuat Penyesuaian sekali

**What to build:** Opening Beranda, Tagihan, or Pengaturan no longer rewrites the data file when nothing changed. The Tagihan screen loads all Penyesuaian in one read and groups them by Kewajiban, so a lease with 100+ Periode Sewa does not do 100+ file reads.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] `_sinkronkanKewajiban` compares the recomputed Kewajiban fields with the stored values and skips `simpanKewajiban` when every field is identical.
- [x] The sync fetches all Penyesuaian for the Perjanjian Sewa once and groups them by `kewajibanId`; it no longer reads per Kewajiban.
- [x] The file repository's `ambilPenyesuaianUntukPerjanjian` reads the data file once and derives both the Kewajiban IDs and the Penyesuaian from that same map.
- [x] The Tagihan screen calls `ambilPenyesuaian()` once for the active lease and groups the result; it does not loop over Periode Sewa.
- [x] Tests with a counting repository fake show that a repeated sync with unchanged data does not call `simpanKewajiban`, and that a Tagihan load reads Penyesuaian once. Existing rendering and totals tests keep passing.
- [x] `sh scripts/check.sh` passes.

## Canonical API
- Model: `Kewajiban` and `Penyesuaian` unchanged.
- Repository: `ambilPenyesuaianUntukPerjanjian(String)` keeps its signature and becomes a single-read query; `simpanKewajiban(List<Kewajiban>)` unchanged.
- Service: `lihatDashboard`, `ambilKewajiban`, and `ambilPenyesuaian({kewajibanId/perjanjianId})` keep their signatures.

## Out of scope
- A combined dashboard query or a new cache layer.
- Schema changes or a database.
- UI redesign of Tagihan or Beranda.
- Tariff consistency (ticket 07), allocation validation (ticket 08), file store (ticket 01), import (ticket 02), photos (tickets 03–04), and reminders (ticket 05).

## Comments
- 1907dc6 implement perbaikan audit
