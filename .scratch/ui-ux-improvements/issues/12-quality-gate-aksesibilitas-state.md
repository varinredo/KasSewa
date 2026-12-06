# 12: Quality gate — aksesibilitas & state polish

**What to build:** Verifikasi akhir seluruh layar untuk aksesibilitas, dark mode, responsif, dan konsistensi state loading/empty/error sebelum rilis UI.

**Blocked by:** 01, 02, 03, 04, 05, 06, 07, 08, 09, 10, 11

**Status:** ready-for-agent

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Acceptance criteria

- [ ] `StatusChip` dan nominal penting punya semantic label yang jelas.
- [ ] Semua target sentuh minimal 48×48.
- [ ] Text scaling tidak menyebabkan overflow pada layar utama.
- [ ] Dark mode tidak memakai warna hardcoded dan kontras teks tetap terbaca.
- [ ] Konten tetap nyaman di lebar tablet (max-width) dan bottom nav full width.
- [ ] Empty, loading, error, dan success state konsisten di semua layar.
- [ ] Smoke test aksesibilitas dan widget test utama lulus.
- [ ] `flutter analyze` dan seluruh test suite lulus.
