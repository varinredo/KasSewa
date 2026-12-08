# 07: Pembayaran: riwayat dan aksi kartu

**What to build:** Tab Pembayaran yang menampilkan total, kartu Pembayaran yang bisa di-expand ke rincian Alokasi per Periode, aksi edit/hapus dengan konfirmasi, dan `Bagikan sisa` FIFO tanpa membuat Periode baru.

**Blocked by:** 02, 03.

**Status:** done

- [x] Header total Pembayaran, tabular (`SCR-19`).
- [x] Kartu menampilkan tanggal, nominal, teralokasi, sisa, catatan; expand menampilkan Alokasi urut Periode (`SCR-20`, `SCR-21`).
- [x] `Bagikan sisa` hanya muncul saat sisa > 0; FIFO ke Tagihan yang ada; SnackBar hasil; tanpa Periode baru (`SCR-22`).
- [x] `Hapus` memakai ConfirmDialog yang menyebut tanggal, nominal, dan Alokasi ikut terhapus (`SCR-23`).
- [x] `Edit` membuka form yang sama dengan data terisi (`SCR-24`).
- [x] FAB `Catat Pembayaran` hadir di tab ini (`NAV-03`).

## Canonical API
- Model: `Pembayaran`, `Alokasi` (existing).
- Repository: `ambilPembayaranUntukPerjanjian`, `simpanPembayaran`, `hapusPembayaran` (existing).
- Service: `ambilRiwayatPembayaran`, `alokasikanSisa`, `hapusPembayaran` (existing).

## Out of scope
- Form catat/edit (ticket 08).
- Prepay Periode masa depan (ditolak).

## Comments

`f03cd2e`: Pembayaran: total, kartu expand Alokasi, edit/hapus berkonfirmasi, Bagikan sisa FIFO tanpa Periode baru, dan FAB.
