# 08: Alokasi wajib menunjuk Kewajiban yang ada

**What to build:** The app owner cannot save a Pembayaran whose Alokasi points at a missing or foreign Kewajiban. A malformed allocation ID is rejected instead of silently keeping money unallocated or creating dozens of empty Periode Sewa.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] `catatPembayaran` and `editPembayaran` reject any Alokasi whose `kewajibanId` is not an existing Kewajiban of the active Perjanjian Sewa, with a clear Indonesian `ArgumentError`.
- [ ] The allocation path no longer creates Periode Sewa from an ID prefix. `_pastikanPeriodeUntukAlokasi` is removed.
- [ ] Valid manual allocations and the existing FIFO auto-allocation still work unchanged.
- [ ] Tests cover: an unknown `kewajibanId` throws; a `kewajibanId` from another Perjanjian Sewa throws; an ID like the next period number does not create new periods; a valid allocation still saves and updates the Kewajiban.
- [ ] `sh scripts/check.sh` passes.

## Canonical API
- Model: `Alokasi` and `Pembayaran` unchanged.
- Repository: unchanged.
- Service: `catatPembayaran` and `editPembayaran` keep their signatures; an invalid Alokasi throws `ArgumentError`.

## Out of scope
- Changing FIFO auto-allocation order or the manual allocation UI.
- Allowing allocation to a future Periode Sewa that does not exist yet.
- Tariff consistency (ticket 07), file store, import, photos, reminders, and scale.
