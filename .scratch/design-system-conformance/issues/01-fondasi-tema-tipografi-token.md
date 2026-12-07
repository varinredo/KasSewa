# 01: Fondasi tema, tipografi, dan token

**What to build:** Seluruh UI memakai satu tema KasSewa yang dapat diverifikasi: Manrope sebagai satu-satunya family, hanya empat role teks dan dua weight, skema warna dari seed teal dengan override tabel §3.1, serta radius/elevasi sesuai tabel §3.4. Setelah ticket ini, layar mana pun yang memakai komponen Material otomatis mengikuti aturan tanpa style ad hoc.

**Blocked by:** None (can start immediately).

**Status:** ready-for-agent

- [ ] Manrope di-bundle dari `assets/fonts/`, terdaftar di `pubspec.yaml`, dan `fontFamily` hanya ditetapkan di `app_theme.dart`.
- [ ] Pemetaan komponen → role (§3.2) diterapkan lewat tema: AppBar, tombol, NavigationBar, input, dialog, chip, dan `MoneyText` hero.
- [ ] Hanya `w400`/`w600` dan empat role teks yang muncul; tidak ada `fontSize` manual di `lib/ui`.
- [ ] `ColorScheme` lengkap di-generate dari seed teal, lalu nilai §3.1 menimpa; widget tidak memakai role di luar tabel (`COL-10`).
- [ ] `AppRadius.control = 4` ditambahkan; tabel radius/elevasi §3.4 diterapkan ke semua komponen yang dipakai.
- [ ] `test/ui/theme_test.dart` mencakup light/dark, kontras pasangan utama, dan larangan style mentah.

## Canonical API
- Model: tidak ada perubahan.
- Repository: tidak ada perubahan.
- Service: tidak ada perubahan.

## Out of scope
- Layout layar individual.
- Komponen bersama §4 (ticket 02).
- Perubahan copy.
