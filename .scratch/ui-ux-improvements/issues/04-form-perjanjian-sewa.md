# 04: Form Perjanjian Sewa

**What to build:** Form `Buat Perjanjian Sewa` yang memakai date picker, input nominal terformat, field opsional, validasi inline, dan loading state pada tombol simpan.

**Blocked by:** 01 — Fondasi UI

**Status:** done

## Canonical API
- Model: `PerjanjianSewa` (yang sudah ada).
- Repository: `simpanPerjanjian` (yang sudah ada).
- Service: `buatPerjanjianSewa` (yang sudah ada).

## Acceptance criteria

- [x] Tanggal mulai dipilih lewat date picker dan ditampilkan konsisten.
- [x] Tarif per **Periode Sewa** memakai `MoneyField` dengan default 600.000 dan validasi > 0.
- [x] Nama pemberi sewa, identitas mobil/plat, dan catatan bersifat opsional.
- [x] Error validasi dan error simpan tampil inline, bukan dialog mentah.
- [x] Tombol simpan menampilkan loading dan tidak bisa ditekan ganda.
- [x] Setelah sukses, layar kembali dan Beranda memuat data terbaru.
- [x] Widget test mencakup validasi tarif, pengisian field opsional, dan alur simpan.

## Comments

- 2026-12-07: Implementasi selesai di `88e4c22`. Form memakai MoneyField, validasi inline, loading state. `sh scripts/check.sh` lulus.
- 2026-12-07: Perbaikan review di `3fd37df` (hapus sinkronisasi ganda, tombol full width, intro const). `sh scripts/check.sh` lulus.
