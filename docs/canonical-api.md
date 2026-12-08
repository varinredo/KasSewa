# Canonical API — KasSewa domain

Satu nama per konsep (lihat `CODING_STANDARDS.md` "Tanpa alias spekulatif"). Hanya nama di bawah ini yang boleh dipakai; alias lainnya dihapus.

## Model (`lib/domain/models/perjanjian_sewa.dart`)
- `PerjanjianSewa`: `id`, `tanggalMulai`, `tarifPerPeriode`, `namaPemberiSewa`, `identitasMobil`, `catatan`, `aktif`, `tanggalBerakhir`, `perubahanTarif`.
- `PerubahanTarif`: `tanggalBerlaku`, `tarifPerPeriode`.

## Model (`lib/domain/models/dashboard_state.dart`)
- `DashboardState`: sealed base.
- `DashboardButuhSetup`.
- `DashboardAktif`: `perjanjian`, `kewajibanPeriodeBerjalan`, `totalTunggakan`.
- `DashboardNonaktif`: `perjanjian`, `jumlahPeriode`, `totalTunggakan`, `totalDibayar`.

## Model (`lib/domain/models/penyesuaian.dart`)

- `Penyesuaian`: `id`, `kewajibanId`, `perjanjianId`, `servisId` (nullable), `tipe` (`TipePenyesuaian.potongan`/`biayaTambahan`), `nominal`, `alasan`, `tanggalPenyesuaian`, `catatan`, `buktiFoto`.
- `TipePenyesuaian`: `potongan`, `biayaTambahan`.

## Model (`lib/domain/models/catatan_servis.dart`)

- `CatatanServis`: `id`, `tanggalServis`, `jenis`, `biaya`, `keterangan`, `buktiFoto`. Tidak ada bengkel, odometer, atau enum jenis.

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
- `ambilPenyesuaianUntukKewajiban(String)`, `ambilPenyesuaianUntukPerjanjian(String)`, `simpanPenyesuaian(Penyesuaian)`, `hapusPenyesuaian(String)`
- `ambilCatatanServis()`, `simpanCatatanServis(CatatanServis)`, `hapusCatatanServis(String)`

## Service (`KasSewaService`)

- Perjanjian/dashboard: `lihatDashboard`, `buatPerjanjianSewa`
- Pembayaran: `catatPembayaran({tanggalBayar, nominal, catatan, alokasi, buktiFoto})`, `editPembayaran({first/id, tanggalBayar, nominal, catatan, alokasi, buktiFoto})`, `hapusPembayaran({first/id})`, `alokasikanSisa({first/id})`, `simpanPembayaran(...)` (upsert)
- Penyesuaian: `tambahPenyesuaian({kewajiban/kewajibanId, tipe, nominal, alasan, tanggalPenyesuaian, catatan, buktiFoto, servisId})`, `editPenyesuaian({first/id, ...})`, `hapusPenyesuaian({first/id})`, `simpanPenyesuaian(...)` (upsert), `ambilPenyesuaian({kewajibanId/perjanjianId})`
- Servis: `tambahCatatanServis({tanggalServis, jenis, biaya, keterangan, buktiFoto, kewajibanId/kewajiban})`, `editCatatanServis({first/id, tanggalServis, jenis, biaya, keterangan, buktiFoto})`, `hapusCatatanServis({first/id})`, `ambilRiwayatServis()`, `ambilTautanServis()` (map Servis → Penyesuaian + Tagihan terkait, SCR-33/37/40)
- Query: `ambilKewajiban({perjanjianId})`, `ambilRiwayatPembayaran({perjanjianId})`, `ambilPembayaran({perjanjianId})`
- Perjanjian Sewa lifecycle: `editPerjanjianSewa({namaPemberiSewa, identitasMobil, catatan})`, `nonaktifkanPerjanjianSewa({tanggalBerakhir})`, `ubahTarif({tarifBaru, tanggalBerlaku})`

## Parameter

Hanya `tanggalBayar`, `nominal`, `alokasi`, `catatan`, `buktiFoto`. Alias `tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `allocations`, `daftarAlokasis` dihapus (issue 03).
## Model (`lib/domain/models/backup_data.dart`)
- `BackupData`: payload backup replace-all: `versi`, `dieksporPada`, `perjanjianAktif`, `kewajiban`, `pembayaran`, `penyesuaian`, `catatanServis`, `buktiFoto`; serialisasi `toJson()`/`fromJson()`/`fromJsonString()`. `buktiFoto` menggabungkan foto Pembayaran, Penyesuaian, dan Catatan Servis.

## Repository (`KasSewaRepository`)
- `ambilBackup()` mengembalikan `BackupData` dari seluruh data aplikasi.
- `gantiSemuaData(BackupData)` mengganti seluruh data aplikasi (replace-all).

## Service (`KasSewaService`)
- `eksporBackup()` mengekspor `BackupData`.
- `validasiBackup(BackupData)` memvalidasi seluruh payload backup.
- `imporBackup(backup)` mengimpor dan mengganti seluruh data (replace-all).

## Model (`lib/domain/models/backup_sumber.dart`)
- `BackupSumber`: `backup` (`BackupData`), `arsip` (`List<int>?`).

## Gateway (`lib/domain/services/backup_file_gateway.dart`)
- `BackupFileGateway`: `pilihFileBackup()` mengembalikan `BackupSumber?`; `pulihkanFoto(BackupSumber)`; `simpanBackup(BackupData)`.
- UI injection param (kanonik): `gateway` (`BackupFileGateway?`). Alias tambahan dilarang.

## Model (`lib/domain/models/pengaturan_pengingat.dart`)
- `PengaturanPengingat`: `aktif`, `jam`, `menit`.

## Repository (`KasSewaRepository`)
- `ambilPengaturanPengingat()`, `simpanPengaturanPengingat(PengaturanPengingat)`.

## Service (`KasSewaService`)
- `aturPengingat({aktif, jam, menit})`, `eligibilitasPengingat(Kewajiban, DateTime)`.
- `sinkronkanPengingat()` (idempotent) menyinkronkan jadwal pengingat untuk semua **Kewajiban**.
- `ketukanPengingat` (stream id **Kewajiban** saat notifikasi pengingat diketuk).
- Constructor menerima `scheduler`/`pengingatScheduler`/`reminderScheduler` opsional (`PengingatScheduler?`).

## Scheduler (`lib/domain/services/pengingat_scheduler.dart`)
- `PengingatScheduler`: `jadwalkanPengingat({kewajiban, pengaturan})`, `batalkanPengingat(String)`, `ketukanPengingat` (stream id **Kewajiban**).

## Gateway (`lib/domain/services/izin_notifikasi.dart`)
- `IzinNotifikasiGateway`: `minta()`, `bukaPengaturanSistem()`.
- `StatusIzinNotifikasi`: `diizinkan`, `ditolak`, `ditolakPermanen`.
- UI injection param (kanonik): `izinNotifikasi` (`IzinNotifikasiGateway?`).

## Gateway (`lib/domain/services/foto_bukti_gateway.dart`)
- `FotoBuktiGateway`: `ambil`, `hapus`, `bersihkanTidakTerpakai(Set<String>)`.
