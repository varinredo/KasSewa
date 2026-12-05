# Canonical API — KasSewa domain

Satu nama per konsep (lihat `CODING_STANDARDS.md` "Tanpa alias spekulatif"). Hanya nama di bawah ini yang boleh dipakai; alias lainnya dihapus.

## Model (`lib/domain/models/pembayaran.dart`)

- `Alokasi`: `nominal` (param & field). Tidak ada `jumlah`/`jumlahAlokasi`.
- `Pembayaran`: `tanggalBayar`, `nominal`, `catatan`, `buktiFoto`, `alokasi`. Tidak ada `tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`. Getter alias `jumlahTeralokasi`/`jumlahBelumDialokasikan` dihapus; pakai `totalDialokasikan`/`sisaBelumDialokasikan`.

## Repository (`KasSewaRepository`)

- `ambilPerjanjianAktif`, `simpanPerjanjian`
- `ambilKewajibanUntukPerjanjian(String)`
- `simpanKewajiban(List<Kewajiban>)`
- `ambilPembayaranUntukPerjanjian(String)`
- `simpanPembayaran(Pembayaran)`
- `hapusPembayaran(String)` (alias `hapusPembayaranById`/`deletePembayaran`/`removePembayaran` dihapus di issue 04)

## Service (`KasSewaService`)

- Perjanjian/dashboard: `lihatDashboard`, `buatPerjanjianSewa`
- Pembayaran: `catatPembayaran({tanggalBayar, nominal, catatan, alokasi})`, `editPembayaran({first/id, tanggalBayar, nominal, catatan, alokasi, buktiFoto})`, `hapusPembayaran({first/id})`, `alokasikanSisa({first/id, alokasi})`, `simpanPembayaran(...)` (upsert)
- Query: `ambilKewajiban({perjanjianId})`, `ambilRiwayatPembayaran({perjanjianId})`, `ambilPembayaran({perjanjianId})`

## Parameter

Hanya `tanggalBayar`, `nominal`, `alokasi`, `catatan`, `buktiFoto`. Alias `tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `allocations`, `daftarAlokasis` dihapus (issue 03).