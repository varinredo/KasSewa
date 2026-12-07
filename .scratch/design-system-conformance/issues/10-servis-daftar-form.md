# 10: Servis: daftar dan form

**What to build:** Tab Servis berisi daftar Servis dengan total biaya, indikator `→ Periode N`, dan FAB; form Servis untuk jenis, tanggal, biaya, keterangan, foto, serta penautan ke Periode dengan konfirmasi bila Tagihan Lunas.

**Blocked by:** 02, 03, 09.

**Status:** ready-for-agent

- [ ] Daftar menampilkan total biaya dan kartu (jenis, tanggal, biaya, `→ Periode N`, `Detail`) (`SCR-33`).
- [ ] FAB `Catat Servis` ada di tab Servis; tidak ada `+` di AppBar (`NAV-03`).
- [ ] Form wajib jenis/tanggal/biaya; keterangan dan foto opsional (`SCR-34`).
- [ ] Foto maks 3 lewat `FotoBuktiField` (`SCR-35`).
- [ ] Switch `Tambahkan ke Tagihan` hanya aktif bila ada Tagihan; picker menampilkan semua Tagihan urut nomor + StatusChip; Tagihan Lunas meminta konfirmasi (`SCR-36`).
- [ ] Simpan membuat Servis + Penyesuaian; sukses pop + SnackBar `Servis tersimpan`.
- [ ] Widget test mencakup validasi, tanpa Tagihan, dan konfirmasi Lunas.

## Canonical API
- Model: `CatatanServis`, `Penyesuaian.servisId` (ticket 09).
- Repository: `simpanCatatanServis` (ticket 09).
- Service: `tambahCatatanServis`, `editCatatanServis`, `ambilRiwayatServis` (ticket 09).

## Out of scope
- Detail/edit/hapus (ticket 11).
- Sinkronisasi tautan (ticket 11).
