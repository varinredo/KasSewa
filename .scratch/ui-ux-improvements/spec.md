# UI/UX Improvement — KasSewa

Status: ready-for-agent

## Problem Statement

Aplikasi KasSewa sudah memiliki alur domain untuk **Perjanjian Sewa**, **Kewajiban**, **Pembayaran**, **Penyesuaian**, backup, dan pengingat, tetapi lapisan UI masih terasa seperti prototipe. Navigasi masih berupa push antar layar tanpa akses cepat, tampilan belum konsisten, input nominal masih mentah, aksi destruktif tidak dikonfirmasi, state **Perjanjian Sewa Nonaktif** justru menampilkan “Belum ada Perjanjian Sewa” yang menyesatkan, ekspor backup hanya menampilkan SnackBar tanpa file, dan pengaturan pengingat belum benar-benar menjadwalkan notifikasi. Pengguna ingin aplikasi yang tenang, cepat dipakai, dan jujur terhadap status datanya.

## Solution

Rombak lapisan UI/UX menjadi aplikasi mobile yang konsisten dan mudah dipindai:

- `AppShell` dengan bottom navigation 4 tab: Beranda, Kewajiban, Pembayaran, Pengaturan.
- Design system ringan: token spacing/radius, tema Material 3 light + dark, komponen bersama, dan wrapper lebar maksimum 600.
- Beranda dengan tiga state eksplisit: aktif, **Perjanjian Sewa Nonaktif**, dan butuh setup.
- Form **Pembayaran** yang menonjolkan nominal, mendukung isi otomatis FIFO, validasi alokasi, dan ringkasan sisa.
- Daftar **Kewajiban** dengan filter status, detail penyesuaian inline, serta tambah/edit/hapus **Penyesuaian**.
- Riwayat **Pembayaran** dengan rincian **Alokasi**, edit/hapus, dan aksi “Alokasikan sisa”.
- Pengaturan terkelompok: Perjanjian, Pengingat, Data; termasuk ekspor/impor backup nyata dan pengingat yang benar-benar dijadwalkan.
- State loading, empty, error, dan success yang konsisten; aksesibilitas minimal; widget test untuk flow utama.

## User Stories

1. As a pemilik aplikasi, I want a bottom navigation with Beranda, Kewajiban, Pembayaran, and Pengaturan, so that I can reach the main areas in one tap.
2. As a pemilik aplikasi, I want the selected tab to reload its data when I switch to it, so that I always see the latest **Kewajiban** and **Pembayaran**.
3. As a pemilik aplikasi, I want the app to follow my device light/dark mode, so that it feels comfortable at any time.
4. As a pemilik aplikasi, I want consistent spacing, typography, and card styling across every screen, so that the app feels intentional rather than assembled piece by piece.
5. As a pemilik aplikasi, I want the current **Periode Sewa** status, amount, remaining balance, and due date in one hero card on Beranda, so that I can answer “is this period paid?” immediately.
6. As a pemilik aplikasi, I want status text (`Belum Bayar`, `Sebagian`, `Lunas`) beside color, so that I can understand status even with color vision differences.
7. As a pemilik aplikasi, I want **Tunggakan** shown as a prominent amount with an explanation, so that I know how much overdue money remains.
8. As a pemilik aplikasi, I want quick actions on Beranda for recording a **Pembayaran** and opening history/settings, so that common tasks are fast.
9. As a pemilik aplikasi, I want Beranda to show a **Perjanjian Sewa Nonaktif** summary with start/end dates, total periods, total paid, and total **Tunggakan**, so that I do not lose context after the rental ends.
10. As a pemilik aplikasi, I want Beranda to stop offering “Buat Perjanjian Sewa” when a **Perjanjian Sewa Nonaktif** already exists, so that I am not led into an error.
11. As a pemilik aplikasi, I want a clear setup empty state with a single CTA when no **Perjanjian Sewa** exists, so that first use is obvious.
12. As a pemilik aplikasi, I want the **Perjanjian Sewa** form to validate the start date and rate before saving, so that I do not create invalid data.
13. As a pemilik aplikasi, I want optional lessor, car identity, and notes fields, so that I can keep useful context without being forced to fill everything.
14. As a pemilik aplikasi, I want currency fields to display thousand separators while I type, so that large amounts are easy to read and check.
15. As a pemilik aplikasi, I want the **Pembayaran** form to default to today and accept a different payment date, so that I can record late or advance payments.
16. As a pemilik aplikasi, I want the payment amount to be the most prominent field, so that I can enter the actual amount quickly.
17. As a pemilik aplikasi, I want an “Isi otomatis (FIFO)” action in the payment form, so that I can allocate to the oldest open **Kewajiban** without typing each field.
18. As a pemilik aplikasi, I want an empty allocation to mean FIFO automatically, so that the common case stays fast.
19. As a pemilik aplikasi, I want to manually edit each allocation, so that I can handle special cases.
20. As a pemilik aplikasi, I want the payment form to show only **Kewajiban** with remaining balance, so that I am not distracted by paid periods.
21. As a pemilik aplikasi, I want the payment form to still show already-allocated **Kewajiban** when editing, so that I can see and adjust the existing allocation.
22. As a pemilik aplikasi, I want a running total of allocated and unallocated amounts, so that I can check the payment before saving.
23. As a pemilik aplikasi, I want the app to reject allocations greater than the payment amount, so that I cannot create inconsistent **Pembayaran**.
24. As a pemilik aplikasi, I want a success confirmation after saving a **Pembayaran**, so that I know the record was stored.
25. As a pemilik aplikasi, I want to edit a **Pembayaran** with its allocations prefilled, so that corrections are low-effort.
26. As a pemilik aplikasi, I want a confirmation dialog before deleting a **Pembayaran**, so that I do not lose a record by accident.
27. As a pemilik aplikasi, I want filter chips `Semua`, `Belum Lunas`, and `Lunas` on the **Kewajiban** list, so that I can focus on what still needs attention.
28. As a pemilik aplikasi, I want each **Kewajiban** card to show period, date range, due date, total, remaining, and status, so that I can audit it at a glance.
29. As a pemilik aplikasi, I want to expand a **Kewajiban** card to see its **Penyesuaian** list, so that I understand why the amount differs from the base rate.
30. As a pemilik aplikasi, I want to add a **Penyesuaian** with type, amount, reason, and optional note, so that discounts and extra charges are auditable.
31. As a pemilik aplikasi, I want to edit a **Penyesuaian**, so that I can correct a wrong reason or amount.
32. As a pemilik aplikasi, I want to delete a **Penyesuaian** only after confirmation, so that adjustments are not lost accidentally.
33. As a pemilik aplikasi, I want the **Kewajiban** totals and status to refresh after a **Penyesuaian** change, so that the displayed balance stays correct.
34. As a pemilik aplikasi, I want the **Pembayaran** history to show date, amount, allocated amount, and unallocated amount, so that I can audit payments quickly.
35. As a pemilik aplikasi, I want to expand a **Pembayaran** to see which **Kewajiban** received each **Alokasi**, so that I can trace where money went.
36. As a pemilik aplikasi, I want an “Alokasikan sisa” action for a **Pembayaran** with unallocated amount, so that I can finish allocation later.
37. As a pemilik aplikasi, I want a FAB on the **Pembayaran** tab to record a new payment, so that the primary action is always in the thumb zone.
38. As a pemilik aplikasi, I want **Pengaturan** grouped into Perjanjian, Pengingat, and Data, so that related actions are easy to find.
39. As a pemilik aplikasi, I want **Pengaturan** to show `Aktif` or `Nonaktif` for the **Perjanjian Sewa**, so that I know its current lifecycle state.
40. As a pemilik aplikasi, I want “Ubah Tarif” to use a date picker and a currency field, so that I can schedule a rate change without typing a date format manually.
41. As a pemilik aplikasi, I want “Nonaktifkan Perjanjian” to require a date and a confirmation, so that ending an agreement is deliberate.
42. As a pemilik aplikasi, I want inactive **Perjanjian Sewa** actions disabled, so that I cannot change a finished agreement by mistake.
43. As a pemilik aplikasi, I want reminder settings with a switch and a time picker, so that I can set a daily reminder time without typing hour/minute fields.
44. As a pemilik aplikasi, I want the app to request notification permission when I enable reminders, so that reminders can actually appear.
45. As a pemilik aplikasi, I want reminders scheduled for every open **Kewajiban**, so that I do not miss a due date beyond the current period.
46. As a pemilik aplikasi, I want reminders cancelled when a **Kewajiban** becomes `Lunas`, so that I am not notified about paid periods.
47. As a pemilik aplikasi, I want “Ekspor Backup” to create and save a JSON file, so that I have a real backup.
48. As a pemilik aplikasi, I want “Impor Backup” to open a JSON file picker, so that I can restore data on a new device.
49. As a pemilik aplikasi, I want a summary and confirmation before an import replaces all data, so that I do not overwrite my records accidentally.
50. As a pemilik aplikasi, I want all tabs to refresh after a backup import, so that I see the restored data immediately.
51. As a pemilik aplikasi, I want empty lists to explain what is missing and offer a relevant CTA, so that I am never stuck on a blank screen.
52. As a pemilik aplikasi, I want load failures to show a friendly message and a “Coba lagi” action, so that I can recover without restarting the app.
53. As a pemilik aplikasi, I want technical exception details hidden outside debug mode, so that the UI stays understandable.
54. As a pemilik aplikasi, I want content constrained on wide screens, so that the app remains readable on tablets.
55. As a pemilik aplikasi, I want touch targets of at least 48×48, so that buttons are easy to tap.
56. As a pemilik aplikasi, I want status chips and key amounts to have semantic labels, so that screen readers can announce them clearly.
57. As a pemilik aplikasi, I want text to remain readable when I increase the system font size, so that the app does not break with accessibility settings.
58. As a pemilik aplikasi, I want dates and currency formatted consistently across screens, so that I can compare records without mental translation.
59. As a pemilik aplikasi, I want destructive actions to use error color and clear wording, so that I understand the consequence before confirming.
60. As a pemilik aplikasi, I want the app to keep all existing domain behavior while the UI changes, so that my records remain correct.

## Implementation Decisions

### UI foundation

- Introduce a single app shell that owns the bottom navigation and the four main tabs. Tab bodies are rebuilt when selected so data is always fresh; detail and form screens remain pushed routes.
- Keep each tab's own `Scaffold`, app bar, and FAB. The shell only provides the navigation bar and the content width constraint.
- Add a light/dark theme built from a teal seed, with `ThemeMode.system`. No widget hardcodes status colors; status mappings use `ColorScheme` tokens.
- Add design tokens for spacing, radius, and motion. Use an 8-point spacing grid with 4-point half steps.
- Add a responsive content wrapper with `maxWidth: 600` and centered content; bottom navigation stays full width.
- Add shared UI components: section card, stat tile, status chip, money field, empty state, error/retry view, loading view, and confirmation dialog.

### Dashboard state

- Add a third dashboard state for an existing but inactive **Perjanjian Sewa Nonaktif**. It carries the agreement, number of periods, total **Tunggakan**, and total paid.
- `totalDibayar` is the sum of recorded **Pembayaran** nominal amounts, not only allocated amounts.
- `lihatDashboard` returns the setup state only when no **Perjanjian Sewa** exists. When a stored agreement exists but is inactive, it returns the nonactive state.
- The nonactive state still uses the existing obligation generation rules so periods up to the end date exist and history remains accessible.
- No multi-agreement support is added. Creating a new agreement after deactivation remains invalid; the UI must not offer it.

### Screen behavior

- Beranda active: hero current period card, **Tunggakan** card, agreement summary, and four quick actions. “Catat Pembayaran” pushes the form; the other quick actions switch tabs.
- Beranda nonactive: summary card, three stat tiles, and history actions. No setup CTA.
- Beranda setup: empty state with one CTA to create an agreement.
- Setup form: date picker, money field with default rate, optional lessor/car/notes, inline error, and a full-width save button with loading state.
- Payment form: date picker, money field, optional note, FIFO auto-fill action, list of open obligations with per-obligation money fields, allocated/unallocated summary, and validation that total allocation does not exceed the payment amount. Empty allocation still means automatic FIFO.
- Kewajiban list: filter chips, status chips, period summary, and an expandable detail area with **Penyesuaian** list plus add/edit/delete actions.
- Pembayaran list: expandable allocation details, edit/delete actions, and “Alokasikan sisa” when unallocated amount is positive.
- Pengaturan: sectioned layout; agreement status and lifecycle actions; reminder switch and time picker; backup export/import; disabled actions when the agreement is inactive.
- All destructive actions use a confirmation dialog: delete **Pembayaran**, delete **Penyesuaian**, deactivate **Perjanjian Sewa**, and import backup replace-all.

### Backup

- Rename the backup file gateway operation for export from “share” semantics to “save” semantics. The gateway contract becomes `pilihFileBackup()` and `simpanBackup(BackupData)`.
- Implement the gateway with the platform file picker: save a JSON file for export and pick a JSON file for import.
- Export writes a dated JSON filename. Import parses the selected file, validates the payload, shows a summary with counts/version, and only then replaces all data.
- After import, refresh the dashboard and all tabs. Show a success message.
- Update the canonical API documentation to reflect the gateway rename. No compatibility alias is added.

### Reminders

- Inject an optional reminder scheduler into the domain service; when absent, reminder synchronization is a no-op so existing tests and non-notification environments keep working.
- Add a service operation that synchronizes reminders for all open **Kewajiban**: schedule eligible ones, cancel paid or ineligible ones.
- Trigger synchronization on app start, after **Pembayaran** changes, after **Penyesuaian** changes, after agreement lifecycle/rate changes, and after reminder settings change.
- The platform adapter initializes timezone data, sets the device local timezone, requests notification permission when reminders are enabled, and uses an inexact Android schedule mode to avoid exact-alarm permission friction.
- Add the Android notification permission. If permission is denied, keep the reminder disabled and show a clear inline message.
- Keep the existing reminder eligibility rules: active setting, unpaid obligation, and due date match.

### Formatting and accessibility

- Add currency input formatting with thousand separators and a parser that ignores separators.
- Use tabular figures for monetary values.
- Disable or label destructive actions with error semantics.
- Add semantic labels for status chips and key amounts.
- Keep minimum 48×48 touch targets and avoid fixed-height text containers.
- Keep all user-facing copy in Indonesian and use the project glossary vocabulary. Avoid “invoice”, “transaksi”, and “cicilan” in UI.

### Canonical API

- Model: `DashboardNonaktif` with `perjanjian`, `jumlahPeriode`, `totalTunggakan`, `totalDibayar`.
- Service: `lihatDashboard` returns `DashboardNonaktif` for an existing inactive agreement.
- Service: reminder synchronization operation (public, idempotent) plus optional scheduler injection.
- Service: no new payment, adjustment, or agreement aliases; existing canonical names stay unchanged.
- Repository: unchanged.
- Backup gateway: `pilihFileBackup()`, `simpanBackup(BackupData)`.
- Scheduler: existing `jadwalkanPengingat` and `batalkanPengingat`; no aliases.
- UI component names are implementation details and are not canonical API.

## Testing Decisions

Good tests assert user-visible behavior and domain outcomes, not private widget structure. Prefer the highest existing seam: pump the whole app with the in-memory repository and fake clock, then interact through visible labels, buttons, and navigation. Domain tests use the existing service seam with fake repository/clock. Platform adapters are exercised through their existing interfaces with fakes; do not test file-picker or notification-plugin internals.

Testing seams:

- Whole-app widget seam: `KasSewaApp` with `InMemoryKasSewaRepository` and `FakeClock`.
- Domain service seam: `KasSewaService` for dashboard state, reminder synchronization, and recalculation.
- Backup gateway seam: existing `BackupFileGateway` interface with a fake implementation.
- Reminder scheduler seam: existing `PengingatScheduler` interface with a fake implementation.

Modules to test:

- Dashboard: active, nonactive, and setup states; nonactive totals; no setup CTA when inactive.
- Navigation: four tabs visible; switching tabs shows the correct screen; tab switch reloads data.
- Payment form: currency input, FIFO auto-fill, open-obligation filtering, edit prefill, overallocation validation, delete confirmation.
- Kewajiban: filter chips, expandable adjustment list, add/edit/delete adjustment, recalculation after change.
- Pembayaran: expandable allocation details, edit/delete, “Alokasikan sisa” action.
- Settings: inactive status/disabled actions, reminder switch/time picker, export/import flow with fake gateway, import summary confirmation.
- Reminders: schedule/cancel synchronization through fake scheduler.
- Formatting: currency formatter and parser; date formatter consistency.
- Accessibility smoke: status chips expose text; primary actions are tappable at required size.

Prior art:

- `test/widget_test.dart` for whole-app widget tests.
- `test/domain/kassewa_service_test.dart` for dashboard and service behavior.
- `test/helpers/fakes.dart` for in-memory repository and fake clock.
- Existing domain tests for payment, adjustment, lifecycle, backup, and reminder behavior.

No golden tests are required in this scope. Existing tests must keep passing; update widget tests where navigation changes visible structure.

## Out of Scope

- Multi-**Perjanjian Sewa** support or creating a new agreement after deactivation.
- Bukti Foto capture, picker, storage, or display in the UI.
- Cloud sync, online backup, accounts, or multi-device sync.
- Multiple cars or multiple concurrent agreements.
- Localization beyond Indonesian.
- Golden tests and full visual regression testing.
- Exact-alarm permission and guaranteed exact-time delivery.
- Tablet multi-pane layouts beyond the max-width content wrapper.
- Reworking domain formulas for **Kewajiban**, **Alokasi**, or **Penyesuaian** beyond the new dashboard state and reminder synchronization.
- Notification deep links into a specific **Kewajiban**.

## Further Notes

- Design reference: `docs/ui-ux-design.md`.
- Domain reference: `GLOSSARY.md` and `docs/adr/0001-satu-perjanjian-sewa-per-data.md`.
- New dependencies: platform file picker and device timezone lookup.
- Implementation order: foundation (theme, shell, shared components) → dashboard state → screens → backup → reminders → tests.
- Implementation tickets: `issues/01` through `issues/12`, numbered in dependency order.
- Every implementation issue must declare its Canonical API before coding, per repository standards.
