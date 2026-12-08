# 05: Pengingat Jatuh Tempo berikutnya dijadwalkan lebih awal

**What to build:** The app owner receives a reminder for the next Jatuh Tempo even if they do not open the app on the due date. Any open before the due date schedules the unpaid Kewajiban, and the next Periode Sewa is projected one step ahead so its reminder exists before the period is stored. Paid Kewajiban and inactive leases are cancelled. The timezone and notification plugin initialize once.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [x] `eligibilitasPengingat` returns true when reminders are active, the Kewajiban is not lunas, and `Jatuh Tempo >= today` (date-only). Past-due or paid Kewajiban are cancelled.
- [x] `sinkronkanPengingat` reads `PengaturanPengingat` once and uses a private eligibility check per Kewajiban; it does not read the repository for each item.
- [x] For an active Perjanjian Sewa, the sync schedules every eligible stored Kewajiban, then builds one transient next Kewajiban — same ID, number, start/end, Jatuh Tempo, and tariff logic as the generator — and schedules it without persisting it.
- [x] The transient Kewajiban's notification payload is the same ID the real period will receive, so tapping it opens the correct card after the period is created.
- [x] If the Perjanjian Sewa is inactive, all reminders are cancelled and no next period is projected.
- [x] `LocalPengingatScheduler` initializes timezone data and the notification plugin once through a memoized future. Scheduling and cancellation await it; initialization failures are logged in debug instead of being silently swallowed.
- [x] Turning reminders off cancels all schedules; changing the reminder time reschedules the next Jatuh Tempo.
- [x] Tests cover: a date before Jatuh Tempo schedules the current Kewajiban; the projected next Kewajiban has the generator's ID and date and is not persisted; paid, past-due, and inactive periods are cancelled; reminders off cancels; a time change reschedules. The existing test that asserts due-today-only eligibility is updated.
- [x] `DESIGN.md` SCR-58 and the relevant `docs/canonical-api.md` semantics are updated. `sh scripts/check.sh` passes.

## Canonical API
- Model: `Kewajiban` and `PengaturanPengingat` unchanged.
- Repository: `ambilPengaturanPengingat` and `simpanPengaturanPengingat` unchanged.
- Service: `eligibilitasPengingat(Kewajiban, DateTime)` keeps its signature with the new future-date semantics; `sinkronkanPengingat()` keeps its signature.
- Scheduler: `PengingatScheduler` unchanged; `LocalPengingatScheduler` gains memoized initialization internally.

## Out of scope
- Background scheduling, WorkManager, or a server push.
- Exact-alarm permission; inexact Android alarms stay.
- Scheduling more than one future period ahead.
- Notification copy, channel, importance, or tap-navigation redesign.
- File store, import, photo, scale, tariff, and allocation tickets.

## Comments
- 1907dc6 implement perbaikan audit
