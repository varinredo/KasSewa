# 11: Pengingat — scheduler, izin, timezone

**What to build:** Pengaturan pengingat benar-benar menjadwalkan notifikasi lokal: switch + time picker, izin Android, timezone perangkat, dan sinkronisasi jadwal untuk semua **Kewajiban** terbuka.

**Blocked by:** 09 — Pengaturan grouping & lifecycle

**Status:** done

## Canonical API
- Model: `PengaturanPengingat`, `Kewajiban` (yang sudah ada).
- Repository: `ambilPengaturanPengingat`, `simpanPengaturanPengingat` (yang sudah ada).
- Service: `aturPengingat`, `eligibilitasPengingat`, dan operasi sinkronisasi pengingat yang idempotent (baru).
- Scheduler: `PengingatScheduler` dengan `jadwalkanPengingat` dan `batalkanPengingat` (yang sudah ada).

## Acceptance criteria

- [x] Section Pengingat punya switch aktif/nonaktif dan `showTimePicker`; perubahan tersimpan.
- [x] Saat pengingat diaktifkan, aplikasi meminta izin notifikasi Android.
- [x] Jika izin ditolak, switch tetap nonaktif dan pesan jelas ditampilkan.
- [x] Scheduler menerima timezone perangkat sebelum menjadwalkan.
- [x] Sinkronisasi menjadwalkan semua **Kewajiban** terbuka yang eligible dan membatalkan yang lunas/tidak eligible.
- [x] Sinkronisasi berjalan saat aplikasi mulai, setelah perubahan **Pembayaran**/**Penyesuaian**/perjanjian, dan setelah pengaturan pengingat berubah.
- [x] `KasSewaService` menerima scheduler opsional; tanpa scheduler, sinkronisasi menjadi no-op dan tes lama tetap lulus.
- [x] Tes memakai fake `PengingatScheduler` untuk schedule/cancel/resync.
- [x] Widget test mencakup switch, time picker, dan state izin ditolak.
