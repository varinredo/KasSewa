# 14: Pengingat: jadwal hari jatuh tempo + routing

**What to build:** Notifikasi lokal pada hari jatuh tempo untuk Tagihan belum lunas, dengan copy tetap, tap yang membuka tab Tagihan dan meng-expand kartu Periode terkait, serta penanganan izin ditolak permanen.

**Blocked by:** 03, 12.

**Status:** done

- [x] Pengingat dijadwalkan hanya pada hari jatuh tempo untuk Tagihan belum lunas dan dibatalkan saat lunas/nonaktif (`SCR-58`).
- [x] Judul `Pengingat sewa`, body `Periode N jatuh tempo hari ini: Rp X`.
- [x] Tap membuka tab Tagihan dengan kartu Periode itu ter-expand.
- [x] Izin ditolak: switch off, pesan inline, `Buka pengaturan sistem` bila permanen (`SCR-45`).
- [x] Sinkronisasi dijalankan saat app start dan setelah perubahan Pembayaran, Penyesuaian, tarif, siklus hidup, atau pengaturan.
- [x] Test memakai fake scheduler: jadwal, batal, dan routing.

## Canonical API
- Model: `PengaturanPengingat`, `Kewajiban` (existing).
- Repository: `ambilPengaturanPengingat` (existing).
- Service: `aturPengingat`, `sinkronkanPengingat`, `eligibilitasPengingat` (existing).
- Scheduler: `PengingatScheduler.jadwalkanPengingat`, `batalkanPengingat` (existing).

## Out of scope
- Pengingat berulang untuk Tunggakan (ditolak; hanya hari jatuh tempo).
- Exact alarm.

## Comments

`9628ab8`: Pengingat hari jatuh tempo dengan copy tetap, routing tap ke kartu Periode, dan sinkronisasi setelah mutasi/pengaturan.
