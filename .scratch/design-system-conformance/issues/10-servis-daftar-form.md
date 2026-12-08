# 10: Servis: daftar dan form

**What to build:** Tab Servis berisi daftar Servis dengan total biaya, indikator `→ Periode N`, dan FAB; form Servis untuk jenis, tanggal, biaya, keterangan, foto, serta penautan ke Periode dengan konfirmasi bila Tagihan Lunas.

**Blocked by:** 02, 03, 09.

**Status:** done

- [x] Daftar menampilkan total biaya dan kartu (jenis, tanggal, biaya, `→ Periode N`, `Detail`) (`SCR-33`).
- [x] FAB `Catat Servis` ada di tab Servis; tidak ada `+` di AppBar (`NAV-03`).
- [x] Form wajib jenis/tanggal/biaya; keterangan dan foto opsional (`SCR-34`).
- [x] Foto maks 3 lewat `FotoBuktiField` (`SCR-35`).
- [x] Switch `Tambahkan ke Tagihan` hanya aktif bila ada Tagihan; picker menampilkan semua Tagihan urut nomor + StatusChip; Tagihan Lunas meminta konfirmasi (`SCR-36`).
- [x] Simpan membuat Servis + Penyesuaian; sukses pop + SnackBar `Servis tersimpan`.
- [x] Widget test mencakup validasi, tanpa Tagihan, dan konfirmasi Lunas.

## Canonical API
- Model: `CatatanServis`, `Penyesuaian.servisId` (ticket 09).
- Repository: `simpanCatatanServis` (ticket 09).
- Service: `tambahCatatanServis`, `editCatatanServis`, `ambilRiwayatServis` (ticket 09).

## Out of scope
- Detail/edit/hapus (ticket 11).
- Sinkronisasi tautan (ticket 11).

## Comments

`4572349`: Servis: daftar dengan total biaya dan indikator Periode, FAB Catat Servis, form dengan foto dan penautan Tagihan (konfirmasi bila Lunas).
