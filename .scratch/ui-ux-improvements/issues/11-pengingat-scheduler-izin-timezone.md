# 11: Pengingat — scheduler, izin, timezone

**What to build:** Pengaturan pengingat benar-benar menjadwalkan notifikasi lokal: switch + time picker, izin Android, timezone perangkat, dan sinkronisasi jadwal untuk semua **Kewajiban** terbuka.

**Blocked by:** 09 — Pengaturan grouping & lifecycle

**Status:** ready-for-agent

## Canonical API
- Model: `PengaturanPengingat`, `Kewajiban` (yang sudah ada).
- Repository: `ambilPengaturanPengingat`, `simpanPengaturanPengingat` (yang sudah ada).
- Service: `aturPengingat`, `eligibilitasPengingat`, dan operasi sinkronisasi pengingat yang idempotent (baru).
- Scheduler: `PengingatScheduler` dengan `jadwalkanPengingat` dan `batalkanPengingat` (yang sudah ada).

## Acceptance criteria

- [ ] Section Pengingat punya switch aktif/nonaktif dan `showTimePicker`; perubahan tersimpan.
- [ ] Saat pengingat diaktifkan, aplikasi meminta izin notifikasi Android.
- [ ] Jika izin ditolak, switch tetap nonaktif dan pesan jelas ditampilkan.
- [ ] Scheduler menerima timezone perangkat sebelum menjadwalkan.
- [ ] Sinkronisasi menjadwalkan semua **Kewajiban** terbuka yang eligible dan membatalkan yang lunas/tidak eligible.
- [ ] Sinkronisasi berjalan saat aplikasi mulai, setelah perubahan **Pembayaran**/**Penyesuaian**/perjanjian, dan setelah pengaturan pengingat berubah.
- [ ] `KasSewaService` menerima scheduler opsional; tanpa scheduler, sinkronisasi menjadi no-op dan tes lama tetap lulus.
- [ ] Tes memakai fake `PengingatScheduler` untuk schedule/cancel/resync.
- [ ] Widget test mencakup switch, time picker, dan state izin ditolak.
