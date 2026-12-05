# 03: Hapus alias parameter di KasSewaService

**What to build:** Method `KasSewaService` hanya menerima parameter kanonik (`tanggalBayar`, `nominal`, `alokasi`, `catatan`, `buktiFoto`). Parameter alias (`tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `allocations`, `daftarAlokasis`) dihapus dari semua method.

**Blocked by:** 02 - Hapus alias method di KasSewaService

**Status:** ready-for-agent

- [ ] Tidak ada parameter alias spekulatif yang tersisa.
- [ ] Tanda tangan method kanonik tetap konsisten.
- [ ] `flutter analyze` bersih setelah perubahan ini.
