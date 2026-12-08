# 04: Onboarding tiga langkah

**What to build:** Alur tiga langkah (Sewa, Tarif, Pengingat) yang dibuka dari CTA Beranda, dengan validasi inline, preview catch-up bila tanggal mulai lampau, konfirmasi buang, dan pembuatan Sewa di akhir. Izin notifikasi ditolak tetap membolehkan selesai dengan pengingat nonaktif.

**Blocked by:** 02, 03.

**Status:** done

- [x] Tiga langkah dengan progress titik; `Lewati` hanya di langkah 3 (`SCR-01`, `SCR-02`).
- [x] Tanggal mulai wajib dan tidak boleh masa depan; tarif default Rp 600.000 dan wajib > 0.
- [x] Tanggal mulai lampau menampilkan `N Periode · total Rp X` sebelum `Mulai`.
- [x] Back di tengah alur meminta konfirmasi buang; tidak ada data tersimpan sebelum `Mulai` (`SCR-59`).
- [x] Izin notifikasi ditolak: pesan inline, pengingat nonaktif, alur tetap selesai (`SCR-03`).
- [x] Sukses membuat Sewa, menutup onboarding, dan menampilkan SnackBar `Sewa dibuat`.
- [x] Widget test mencakup validasi, catch-up preview, discard, dan izin ditolak.

## Canonical API
- Model: `PerjanjianSewa` (existing).
- Repository: `KasSewaRepository.simpanPerjanjian` (existing).
- Service: `KasSewaService.buatPerjanjianSewa` (existing).

## Out of scope
- Edit Sewa setelah dibuat (ticket 12).
- Pengingat platform (ticket 14).

## Comments

`0d31569`: Onboarding tiga langkah (Sewa, Tarif, Pengingat) dengan validasi inline, preview catch-up, konfirmasi buang, dan izin notifikasi ditolak tetap menyelesaikan alur.
