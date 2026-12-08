# 07: Ubah tarif menyimpan total yang konsisten dalam satu tulis

**What to build:** After a tariff change, the app owner never sees a Kewajiban with the new principal but the old total, remaining amount, or status, even if the app stops before the follow-up sync. The stored period list is internally consistent as soon as the tariff change returns.

**Blocked by:** 06 — Baca ledger tidak menulis ulang dan Tagihan memuat Penyesuaian sekali.

**Status:** ready-for-agent

- [x] `ubahTarif` sets `nominalPokok`, `totalJatuhTempo`, `sisa`, and `status` for every affected Kewajiban in the same stored list.
- [x] The calculation reuses the shared Kewajiban helper introduced by ticket 06; it does not duplicate the status or remaining-amount logic.
- [x] No intermediate write contains a new principal with an old total, remaining amount, or status.
- [x] If the follow-up sync fails, the data written by `ubahTarif` is still internally consistent.
- [x] Tests cover: a failure injected into the follow-up sync leaves every stored Kewajiban consistent; existing tariff history behavior and UI preview tests keep passing.
- [x] `sh scripts/check.sh` passes.

## Canonical API
- Model: `Kewajiban` and `PerubahanTarif` unchanged.
- Repository: `simpanKewajiban(List<Kewajiban>)` unchanged.
- Service: `ubahTarif({tarifBaru, tanggalBerlaku})` keeps its signature.

## Out of scope
- Redesigning tariff history or the tariff preview dialog.
- Changing which Periode Sewa are affected by a tariff date.
- Allocation validation (ticket 08), file store, import, photos, reminders, and scale.

## Comments
- 1907dc6 implement perbaikan audit
