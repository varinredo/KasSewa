# 01: Hapus alias di model Pembayaran & Alokasi

**What to build:** Model `Pembayaran` dan `Alokasi` hanya menerima dan mengekspos parameter/getter kanonik (`tanggalBayar`, `nominal`, `catatan`, `buktiFoto`, `alokasi` untuk `Pembayaran`; `nominal` untuk `Alokasi`). Semua alias spekulatif (`tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `jumlahAlokasi`) dihapus.

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] `Pembayaran` hanya memiliki constructor parameter kanonik.
- [ ] `Alokasi` hanya memiliki constructor parameter kanonik.
- [ ] Tidak ada getter alias yang tersisa.
- [ ] `flutter analyze` bersih setelah perubahan ini.
