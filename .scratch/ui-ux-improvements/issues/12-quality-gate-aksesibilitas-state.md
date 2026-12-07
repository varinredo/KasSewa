# 12: Quality gate — aksesibilitas & state polish

**What to build:** Verifikasi akhir seluruh layar untuk aksesibilitas, dark mode, responsif, dan konsistensi state loading/empty/error sebelum rilis UI.

**Blocked by:** 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11

**Status:** done

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Acceptance criteria

- [x] `StatusChip` dan nominal penting punya semantic label yang jelas.
- [x] Semua target sentuh minimal 48×48.
- [x] Text scaling tidak menyebabkan overflow pada layar utama.
- [x] Dark mode tidak memakai warna hardcoded dan kontras teks tetap terbaca.
- [x] Konten tetap nyaman di lebar tablet (max-width) dan bottom nav full width.
- [x] Empty, loading, error, dan success state konsisten di semua layar.
- [x] Smoke test aksesibilitas dan widget test utama lulus.
- [x] `flutter analyze` dan seluruh test suite lulus.

## Comments

- 0f55367: quality gate aksesibilitas & state polish — perbaikan overflow text scaling, touch target 48, snackbar konsisten, iconButtonTheme.
- dad13b8: review fixes — touch target kewajiban, snackbar a11y konsisten.
- 83dc1dc: test(ui): accessibility smoke.
