# 01: Fondasi app + setup Perjanjian Sewa + Kewajiban periode berjalan

**What to build:** Bangun fondasi aplikasi Flutter KasSewa (offline, data lokal) dengan seam domain `repository + clock`. Pengguna bisa membuat Perjanjian Sewa pertama (tanggal mulai, tarif default 600.000, nama pemberi sewa opsional, identitas mobil/plat opsional, catatan opsional). Setelah ada Perjanjian Sewa aktif, aplikasi menghasilkan Periode Sewa 7 hari berurutan dari tanggal mulai sampai periode berjalan saat ini, dengan jatuh tempo di hari terakhir periode (bayar di belakang), lalu menampilkan Kewajiban periode berjalan (nominal, sisa, jatuh tempo, status) dan total Tunggakan pada layar utama. Sertakan empty/setup state saat belum ada Perjanjian Sewa.

**Blocked by:** None (bisa langsung mulai)

**Status:** ready-for-agent

## Acceptance criteria

- [ ] Pengguna baru melihat state setup dan tidak bisa mencatat sebelum Perjanjian Sewa dibuat.
- [ ] Pengguna bisa membuat Perjanjian Sewa dengan field wajib (tanggal mulai, tarif per periode) dan field opsional (pemberi sewa, identitas mobil/plat, catatan); tarif default 600.000.
- [ ] Periode Sewa dibuat otomatis sebagai siklus 7 hari berurutan dari tanggal mulai sampai periode berjalan saat ini (tidak jauh ke depan).
- [ ] Setiap Kewajiban punya jatuh tempo hari terakhir Periode Sewa dan status awal Belum Bayar dengan sisa = nominal dasar.
- [ ] Layar utama menampilkan Kewajiban periode berjalan (jatuh tempo, nominal, sisa, status) dan total Tunggakan/belum lunas yang sudah jatuh tempo.
- [ ] Tes domain (di atas seam repository + clock) mencakup generate periode, jatuh tempo bayar di belakang, dan perhitungan status/Tunggakan dasar.
