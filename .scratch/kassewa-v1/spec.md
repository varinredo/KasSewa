# KasSewa v1 — Pencatatan Sewa Mobil Mingguan

Status: ready-for-agent

## Problem Statement

Pemilik aplikasi menyewa 1 mobil untuk kerja (GoCar) dengan kewajiban bayar sewa mingguan (rujukan 600.000 per minggu). Saat ini pencatatan pembayaran sewa belum terstruktur, sehingga sulit memastikan periode mana yang sudah dibayar, mana yang belum/lunas sebagian, berapa total tunggakan, serta kapan ada potongan/biaya tambahan (mis. mobil tidak operasional atau servis dipotong ke sewa). Pemilik aplikasi butuh cara sederhana di Android untuk mencatat dan memantau kewajiban serta pembayaran sewa secara pribadi, offline, dengan bukti dan riwayat yang bisa dipercaya.

## Solution

Bangun aplikasi Android personal "KasSewa" (Flutter/Dart, offline-first, data lokal) untuk mengelola 1 Perjanjian Sewa aktif, menghasilkan Periode Sewa mingguan otomatis, melacak Kewajiban per periode (Belum Bayar/Sebagian/Lunas + indikator Terlambat), mencatat Pembayaran aktual dengan Alokasi fleksibel (termasuk parsial, bayar gabungan, kelebihan, sisa belum dialokasikan), mencatat Penyesuaian (potongan/biaya tambahan) beserta Bukti Foto, serta menyediakan pengingat lokal dan backup/restore file lokal.

## User Stories

1. As a pemilik aplikasi, I want to create a Perjanjian Sewa when I first use the app, so that the app has the start date and weekly rate needed to calculate my rent obligations.
2. As a pemilik aplikasi, I want to enter the agreement start date, so that Periode Sewa are calculated as 7-day cycles from that date.
3. As a pemilik aplikasi, I want to set a default weekly rate (default 600.000) for a Perjanjian Sewa, so that new Kewajiban use the correct base amount.
4. As a pemilik aplikasi, I want to optionally record the lessor name and car identity/plate, so that the agreement context is clear to me later.
5. As a pemilik aplikasi, I want to optionally add notes to a Perjanjian Sewa, so that I can remember important agreement details.
6. As a pemilik aplikasi, I want the app to support only one active Perjanjian Sewa at a time in v1, so that the workflow stays simple and focused.
7. As a pemilik aplikasi, I want to see the active Perjanjian Sewa details, so that I can confirm the current rent setup.
8. As a pemilik aplikasi, I want to mark a Perjanjian Sewa as inactive with an end date, so that I can stop tracking when I no longer rent the car without losing history.
9. As a pemilik aplikasi, I want period generation to stop after the agreement end date, so that I do not see irrelevant future obligations.
10. As a pemilik aplikasi, I want to keep all past Perjanjian Sewa, Kewajiban, Pembayaran, and Penyesuaian history after deactivation, so that my records remain auditable.
11. As a pemilik aplikasi, I want to change the weekly rate going forward with an effective date, so that new periods use the new rate when rent changes.
12. As a pemilik aplikasi, I want existing periods to keep their old rate snapshot when the rate changes, so that historical obligations do not change unexpectedly.
13. As a pemilik aplikasi, I want the app to automatically generate Periode Sewa sequentially from the agreement start date up to the current period, so that I do not have to create periods manually.
14. As a pemilik aplikasi, I want the app to not generate periods far into the future, so that the obligation list stays relevant.
15. As a pemilik aplikasi, I want a Periode Sewa to represent a 7-day rental cycle, so that the rent period matches the real rental arrangement.
16. As a pemilik aplikasi, I want each Kewajiban to be due on the last day of its Periode Sewa (pay in arrears), so that due dates match how I pay.
17. As a pemilik aplikasi, I want the app to mark a Kewajiban as late (Terlambat indicator) only after the due date when it is not fully paid, so that I can see overdue obligations clearly.
18. As a pemilik aplikasi, I want each Kewajiban to have a status of Belum Bayar, Sebagian, or Lunas, so that I know its payment state at a glance.
19. As a pemilik aplikasi, I want Kewajiban status to be calculated from allocated payment amounts and adjustments, so that status is always consistent.
20. As a pemilik aplikasi, I want to see the base amount, total adjustments, total due, total allocated, and remaining amount for each Kewajiban, so that I understand how the balance was calculated.
21. As a pemilik aplikasi, I want the home screen to show the current period's Kewajiban status, due date, amount, and remaining balance, so that I can answer "is this week paid?" quickly.
22. As a pemilik aplikasi, I want the home screen to show total Tunggakan/remaining unpaid amount for overdue obligations, so that I know how much I owe in total.
23. As a pemilik aplikasi, I want a primary "Catat Pembayaran" action from the home screen, so that recording a payment is fast.
24. As a pemilik aplikasi, I want to access Kewajiban and Pembayaran history from the home screen, so that I can review past records.
25. As a pemilik aplikasi, I want to see a list of Kewajiban by period, so that I can review paid and unpaid weeks.
26. As a pemilik aplikasi, I want to filter or easily distinguish overdue, partial, unpaid, and paid Kewajiban, so that I can focus on what needs attention.
27. As a pemilik aplikasi, I want to record a Pembayaran with payment date and actual amount, so that I can capture what I really paid.
28. As a pemilik aplikasi, I want to record a Pembayaran amount that is different from the weekly rate, so that partial payments and lump-sum payments are supported.
29. As a pemilik aplikasi, I want to optionally add a note to a Pembayaran, so that I can record context like "paid late" or "cash transfer".
30. As a pemilik aplikasi, I want to attach zero or more Bukti Foto to a Pembayaran from camera or gallery, so that I can keep proof of payment.
31. As a pemilik aplikasi, I want Bukti Foto to be stored locally in app storage, so that proof remains available offline.
32. As a pemilik aplikasi, I want to view attached Bukti Foto for a Pembayaran, so that I can verify proof later.
33. As a pemilik aplikasi, I want to remove an attached Bukti Foto from a Pembayaran, so that I can fix mistaken attachments.
34. As a pemilik aplikasi, I want one Pembayaran to be allocatable to one or more Kewajiban, so that I can record paying multiple periods at once.
35. As a pemilik aplikasi, I want the app to default allocation to the oldest unpaid/partially paid Kewajiban first (FIFO), so that common payment entry is quick.
36. As a pemilik aplikasi, I want to manually adjust allocation before saving a Pembayaran, so that I can handle special cases.
37. As a pemilik aplikasi, I want to allocate a payment partially to a Kewajiban, so that the remaining balance stays visible.
38. As a pemilik aplikasi, I want to allocate overpayment to a future Kewajiban, so that advance payments are recorded correctly.
39. As a pemilik aplikasi, I want the app to allow creating a future Periode Sewa early only when needed for overpayment allocation, so that advance allocation works without generating many future periods.
40. As a pemilik aplikasi, I want to save a Pembayaran even if some amount is unallocated, so that I do not lose payment records when I am unsure about allocation.
41. As a pemilik aplikasi, I want to see unallocated amount on a Pembayaran, so that I know there is remaining credit to allocate later.
42. As a pemilik aplikasi, I want to edit a Pembayaran, so that I can fix wrong date, amount, note, photos, or allocations.
43. As a pemilik aplikasi, I want to delete a Pembayaran, so that I can remove mistaken entries.
44. As a pemilik aplikasi, I want Alokasi and Kewajiban status to be recalculated automatically after editing or deleting a Pembayaran, so that balances remain correct.
45. As a pemilik aplikasi, I want to view Pembayaran history with date, amount, allocated amount, unallocated amount, and proof indicator, so that I can audit past payments.
46. As a pemilik aplikasi, I want to see which Kewajiban a Pembayaran was allocated to, so that I can trace where money was applied.
47. As a pemilik aplikasi, I want to add a Penyesuaian to a Kewajiban, so that I can record discounts or extra charges that affect the amount due.
48. As a pemilik aplikasi, I want Penyesuaian to support a reduction type (Potongan), so that I can record rent discounts.
49. As a pemilik aplikasi, I want Penyesuaian to support an addition type (Biaya Tambahan), so that I can record agreed extra charges.
50. As a pemilik aplikasi, I want to record Penyesuaian amount, reason, date/note, and optional Bukti Foto, so that the adjustment is auditable.
51. As a pemilik aplikasi, I want the Kewajiban total due to be calculated as base period amount minus total Potongan plus total Biaya Tambahan, so that the final payable amount is accurate.
52. As a pemilik aplikasi, I want to adjust a Kewajiban amount for a holiday or non-operational car period using a Penyesuaian, so that I only pay what was agreed.
53. As a pemilik aplikasi, I want to set a Kewajiban to zero due by adding an adjustment/note when a period is waived, so that waived periods are clearly represented.
54. As a pemilik aplikasi, I want to record a service/repair cost paid by me as a Potongan when it reduces rent, so that the rent deduction is tracked against the right Kewajiban.
55. As a pemilik aplikasi, I want to keep the original base period amount visible even when adjustments exist, so that I can see what changed.
56. As a pemilik aplikasi, I want to edit or delete a Penyesuaian, so that I can correct mistakes.
57. As a pemilik aplikasi, I want Kewajiban totals and status to recalculate after Penyesuaian changes, so that the due balance stays correct.
58. As a pemilik aplikasi, I want optional local reminder notifications on the due day, so that I remember to pay weekly rent.
59. As a pemilik aplikasi, I want the default reminder time to be 08:00 device time with the ability to change or disable it, so that reminders fit my routine.
60. As a pemilik aplikasi, I want reminders to appear only for Kewajiban that are not fully paid, so that I do not get unnecessary notifications.
61. As a pemilik aplikasi, I want to export all app data to a single local backup file, so that I can protect my records.
62. As a pemilik aplikasi, I want the backup export to include Bukti Foto and adjustment/payment records, so that a restore brings back complete history.
63. As a pemilik aplikasi, I want to import a backup file, so that I can move data to a new device or recover from data loss.
64. As a pemilik aplikasi, I want import to replace all current app data only after explicit confirmation, so that I do not accidentally overwrite my records.
65. As a pemilik aplikasi, I want the app to work fully offline for core tracking, so that I can use it without internet.
66. As a pemilik aplikasi, I want my data stored locally on my device, so that my personal rent records remain private by default.
67. As a pemilik aplikasi, I want clear empty/setup states when no agreement exists, so that I know I must create a Perjanjian Sewa first.
68. As a pemilik aplikasi, I want validation that prevents invalid amounts/dates (for example negative values or missing required fields), so that records stay reliable.
69. As a pemilik aplikasi, I want the app to show loading/error feedback for file pick, camera/gallery, backup import/export, and save actions, so that I understand what happened.
70. As a pemilik aplikasi, I want the app UI and currency formatting to be suitable for Indonesian Rupiah (IDR) whole amounts, so that amounts are easy to read.

## Implementation Decisions

- **Product scope**: v1 is a personal, single-user, single-device Android app named KasSewa. No login, no backend, no cloud sync, no multi-user/multi-lessor marketplace features.
- **Tech stack**: Flutter/Dart Android app, offline-first, local on-device persistence. No GoCar integration.
- **Domain vocabulary**: use glossary terms consistently — Perjanjian Sewa, Periode Sewa, Kewajiban, Pembayaran, Bukti Foto, Alokasi, Tunggakan, Penyesuaian.
- **Perjanjian Sewa module**: stores one active agreement at a time with optional lessor name, optional car identity/plate, start date, weekly rate (default 600000), optional note, active/inactive status, and end date when inactive. Historical inactive agreements remain stored.
- **Rate changes**: rate changes are forward-only via a new rate effective date. Periode Sewa/Kewajiban created for periods starting on/after effective date use the new rate; earlier periods keep their stored rate snapshot. No retroactive mutation of historical period amounts.
- **Periode Sewa generation**: generate 7-day consecutive periods from Perjanjian Sewa start date. Due date is the last day of the period (pay in arrears). Generate periods sequentially up to the current period while agreement is active; stop at end date when inactive. Do not pre-generate far-future periods except when explicitly needed to allocate overpayment to a next period.
- **Kewajiban model**: one Kewajiban per Periode Sewa. Tracks base amount (rate snapshot), adjustments, total due, allocated amount, remaining amount, and derived status. Status values: Belum Bayar, Sebagian, Lunas. Terlambat is a derived indicator when current date is after due date and Kewajiban is not Lunas.
- **Penyesuaian model**: adjustment entries attached to a Kewajiban with type (Potongan or Biaya Tambahan), amount, reason, date/note, and optional Bukti Foto. Total due = base amount - sum(Potongan) + sum(Biaya Tambahan). A waived period is represented by adjustments/resulting total due of 0 with reason note.
- **Pembayaran model**: records actual payment date, actual amount (flexible), optional note, and zero-or-more Bukti Foto. Supports edit/delete. Deleting/editing a payment updates Alokasi and triggers Kewajiban recalculation.
- **Bukti Foto**: optional local image attachments for Pembayaran and Penyesuaian; captured from camera or selected from gallery; stored in app-local storage and referenced by records. Backup includes photo files.
- **Alokasi model**: one Pembayaran can be allocated to one or more Kewajiban. Default allocation is FIFO to oldest not-fully-paid Kewajiban; user may manually adjust before save. Partial allocation allowed. Overpayment may be allocated to next period (creating that next period early only when needed). Unallocated remainder is allowed and visible.
- **Calculations**: all money values are IDR whole-number amounts (no decimals). Status/remaining/Tunggakan are derived from stored records, not manually stored flags.
- **Reminders**: optional local scheduled notifications on due day at 08:00 device local time by default; time configurable and feature can be disabled. Notify only when related Kewajiban is not Lunas.
- **Backup/restore**: export/import a single local backup file containing app data and Bukti Foto. Import replaces all current app data after explicit confirmation (no merge in v1).
- **Navigation/scope**: main screen shows current period status (due date, amount, remaining), total Tunggakan/unpaid overdue remaining, primary "Catat Pembayaran" action, and access to Kewajiban/Pembayaran history. Setup flow requires creating Perjanjian Sewa first.
- **Architecture seam**: domain/application logic is separated behind a repository boundary and a clock abstraction. Platform concerns (persistence engine, image picker/camera, notification scheduler, backup file picker/share) are adapters behind small interfaces.

## Testing Decisions

- **What makes a good test**: test external behavior and business outcomes, not implementation details. Tests should assert observable results (generated periods, due dates, status, totals, allocation results, recalculation after edits/deletes, reminder eligibility, backup payload behavior) through public domain/application interfaces.
- **Primary seam**: repository boundary + clock abstraction. Domain/application tests run against in-memory/fake repositories and a controllable clock.
- **Modules/behaviors to test**:
  - Perjanjian Sewa setup/validation and active/inactive lifecycle.
  - Periode Sewa generation (7-day cycles, arrears due date on last day, generate up to current period, stop on end date, create next period early only for advance allocation).
  - Rate change forward-only behavior and historical snapshot preservation.
  - Kewajiban status/total calculation (Belum Bayar/Sebagian/Lunas, Terlambat derived, Tunggakan totals).
  - Penyesuaian behavior (Potongan/Biaya Tambahan, zero-due waived period, recalculation, edit/delete).
  - Pembayaran + Alokasi behavior (FIFO default, manual override, partial, multi-period allocation, overpayment, unallocated remainder, edit/delete recalculation).
  - Backup export/import domain behavior (complete payload shape/contents, replace-all import semantics) at the application boundary; platform file picker/share covered by thin adapter tests if added.
  - Reminder eligibility logic (due day, unpaid only, disabled setting) at domain/application boundary; platform notification scheduling via thin adapter tests if added.
- **Prior art**: no existing automated tests in this repository (greenfield). Establish the first test convention in the Flutter project using standard Flutter/Dart test tooling, keeping domain tests independent from widgets/platform plugins.

## Out of Scope

- Multi-user accounts, login, cloud sync, or backend services.
- Multiple active agreements, multi-car fleet management, or marketplace/lessor management.
- GoCar API integration or automatic import from GoCar.
- Payment gateway, bank transfer integration, or automatic payment verification.
- Complex accounting/tax reports, chat, or document/contract management.
- Merge-mode backup import (v1 uses replace-all with confirmation).
- General personal expense tracker beyond rent-related Penyesuaian that affects Kewajiban.

## Further Notes

- The app is for a real weekly GoCar rental workflow: pay-in-arrears, occasional partial/combined payments, occasional waived/discounted periods, and occasional service-cost deductions from rent.
- The domain glossary is the source of vocabulary for future implementation and issue titles (`GLOSSARY.md`).
- No ADRs exist yet; create ADRs lazily only when a decision meets the ADR bar.
