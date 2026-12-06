# 04: Form Perjanjian Sewa

**What to build:** Form `Buat Perjanjian Sewa` yang memakai date picker, input nominal terformat, field opsional, validasi inline, dan loading state pada tombol simpan.

**Blocked by:** 01 — Fondasi UI

**Status:** ready-for-agent

## Canonical API
- Model: `PerjanjianSewa` (yang sudah ada).
- Repository: `simpanPerjanjian` (yang sudah ada).
- Service: `buatPerjanjianSewa` (yang sudah ada).

## Acceptance criteria

- [ ] Tanggal mulai dipilih lewat date picker dan ditampilkan konsisten.
- [ ] Tarif per **Periode Sewa** memakai `MoneyField` dengan default 600.000 dan validasi > 0.
- [ ] Nama pemberi sewa, identitas mobil/plat, dan catatan bersifat opsional.
- [ ] Error validasi dan error simpan tampil inline, bukan dialog mentah.
- [ ] Tombol simpan menampilkan loading dan tidak bisa ditekan ganda.
- [ ] Setelah sukses, layar kembali dan Beranda memuat data terbaru.
- [ ] Widget test mencakup validasi tarif, pengisian field opsional, dan alur simpan.
