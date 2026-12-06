# KasSewa — UI/UX Design

Dokumen arah desain untuk aplikasi KasSewa. Fokus: kejelasan status sewa, kecepatan mencatat **Pembayaran**, dan rasa tenang saat mengelola uang.

## 1. Prinsip

1. **Nominal adalah raja.** Angka terpenting di setiap layar tampil paling besar; label tidak boleh mengalahkan nilai.
2. **Satu aksi utama per layar.** Home → catat pembayaran. Kewajiban → tinjau/tambah penyesuaian. Pembayaran → tinjau riwayat.
3. **Status selalu eksplisit.** Jangan hanya warna: sertakan teks `Lunas`, `Sebagian`, `Belum Bayar`.
4. **Uang dan data butuh konfirmasi.** Hapus pembayaran, nonaktifkan perjanjian, dan impor backup selalu memakai dialog konfirmasi.
5. **Tenang, bukan ramai.** Palet netral + satu aksen teal; warna error hanya untuk tunggakan/aksi destruktif.
6. **Mobile-first, aman di tablet.** Konten dibatasi `maxWidth: 600`, bottom navigation tetap full width.

## 2. Design Tokens

### Warna

Gunakan `ColorScheme.fromSeed(seedColor: Color(0xFF006A60))` untuk light dan dark. Tidak ada warna hardcoded di widget.

| Token | Light | Dark | Pemakaian |
|---|---|---|---|
| `primary` | `#006A60` | `#4FD8C4` | aksi utama, status Lunas |
| `onPrimary` | `#FFFFFF` | `#003731` | teks di atas primary |
| `primaryContainer` | `#9FF2E4` | `#005048` | highlight lembut |
| `tertiary` | `#456179` | `#ADCAE6` | status Sebagian |
| `error` | `#BA1A1A` | `#FFB4AB` | tunggakan, aksi destruktif |
| `surface` | `#F5FAF7` | `#0E1513` | latar layar |
| `surfaceContainerLow` | `#FFFFFF` | `#1A211F` | kartu |
| `outlineVariant` | `#BEC9C5` | `#3F4946` | border tipis |

Aturan 60/30/10: 60% surface netral, 30% teks/elemen gelap, 10% aksen teal.

### Tipografi

Satu family (Roboto/Material default). Maksimal 4 ukuran dan 2 weight.

| Peran | Style | Weight | Contoh |
|---|---|---|---|
| Hero amount | `headlineMedium` 28 | 600 | `Rp 600.000` |
| Judul kartu | `titleMedium` 16 | 600 | `Periode berjalan` |
| Body | `bodyMedium` 14 | 400 | keterangan, tanggal |
| Label | `labelSmall` 11 | 500 | status chip, caption |

Nominal memakai `FontFeature.tabularFigures()` agar digit tidak bergeser.

### Spacing (grid 4/8)

| Token | Nilai | Pemakaian |
|---|---|---|
| `xs` | 4 | gap ikon-teks |
| `sm` | 8 | gap antar baris |
| `md` | 12 | padding internal kecil |
| `lg` | 16 | padding layar & kartu |
| `xl` | 24 | jarak antar section |
| `xxl` | 32 | jarak sebelum aksi utama |

### Radius & Elevasi

- Kartu: radius 12, elevation 1 (soft), padding 16.
- Dialog/bottom sheet: radius 16.
- Chip: pill (999).
- Tombol: radius 12.

### Motion

- Transisi status: `AnimatedSwitcher` 200 ms.
- Expand/collapse: `AnimatedSize` 220 ms, `Curves.easeOutCubic`.
- Snackbar sukses: ikon centang, 3 detik.

## 3. Komponen Bersama

| Komponen | Isi | Catatan |
|---|---|---|
| `SectionCard` | judul opsional + child + padding 16 | pengganti `Card + Padding` berulang |
| `StatTile` | label, nilai, caption opsional | nilai memakai tabular figures |
| `StatusChip` | teks status + warna token | Lunas=`primary`, Sebagian=`tertiary`, Belum Bayar=`error` |
| `MoneyField` | `TextFormField` + formatter ribuan + validator | nilai internal integer rupiah |
| `EmptyState` | ikon, judul, deskripsi, CTA opsional | wajib punya CTA kontekstual |
| `ErrorRetry` | pesan ramah + tombol `Coba lagi` | detail teknis hanya debug |
| `LoadingView` | spinner + teks opsional | tidak memblokir seluruh layar selamanya |
| `ConfirmDialog` | judul, isi, aksi batal/konfirmasi | aksi destruktif memakai warna error |

## 4. Navigasi

`AppShell` dengan `NavigationBar` 4 tab:

| Tab | Ikon | Isi |
|---|---|---|
| Beranda | `home_outlined` | dashboard |
| Kewajiban | `receipt_long_outlined` | daftar + filter + penyesuaian |
| Pembayaran | `payments_outlined` | riwayat + FAB catat |
| Pengaturan | `settings_outlined` | perjanjian, pengingat, data |

- Instance tab dibuat ulang saat switch agar data segar.
- Detail/edit tetap `Navigator.push`.
- FAB `Catat Pembayaran` hanya di tab Pembayaran.
- Home quick actions: `Catat Pembayaran` push form; tiga lainnya switch tab.

## 5. Layar

### 5.1 Beranda — Perjanjian Sewa Aktif

Urutan visual:

1. **Hero card** `Periode berjalan`
   - `StatusChip`
   - nominal `totalJatuhTempo` (hero 28)
   - `Sisa Rp ...`
   - tanggal jatuh tempo
   - progress bar pembayaran (alokasi / total)
2. **Card Tunggakan**
   - nominal besar; warna error jika > 0
   - caption penjelas
3. **Card Perjanjian Sewa**
   - mobil, pemberi sewa, tarif per **Periode Sewa**, tanggal mulai
4. **Quick actions** 2×2
   - `Catat Pembayaran` (FilledButton, full width)
   - `Riwayat Kewajiban`, `Riwayat Pembayaran`, `Pengaturan` (OutlinedButton)

Copy status: `Belum Bayar`, `Sebagian`, `Lunas`. Jangan memakai “invoice” atau “transaksi”.

### 5.2 Beranda — Perjanjian Sewa Nonaktif

1. Hero card `Perjanjian Sewa Nonaktif` + rentang tanggal.
2. Tiga `StatTile`: jumlah periode, total dibayar, total tunggakan.
3. Dua tombol: `Riwayat Kewajiban`, `Riwayat Pembayaran`.
4. Tidak ada tombol `Buat Perjanjian Sewa`.

### 5.3 Beranda — Butuh Setup

`EmptyState`:

- Ikon `assignment_outlined`
- Judul: `Belum ada Perjanjian Sewa`
- Deskripsi: `Buat Perjanjian Sewa dulu untuk mulai mencatat Kewajiban per Periode Sewa.`
- CTA: `Buat Perjanjian Sewa`

### 5.4 Buat Perjanjian Sewa

- AppBar `Buat Perjanjian Sewa`.
- Intro singkat 1–2 baris.
- Form:
  - Tanggal mulai (date picker)
  - Tarif per **Periode Sewa** (`MoneyField`, default 600.000)
  - Nama pemberi sewa (opsional)
  - Identitas mobil / plat (opsional)
  - Catatan (opsional, multiline)
- Error inline di atas tombol.
- Tombol simpan full width di bawah; loading state di tombol.
- Setelah sukses: pop + Home refresh.

### 5.5 Catat / Edit Pembayaran

- AppBar `Catat Pembayaran` / `Edit Pembayaran`.
- Tanggal bayar (date picker).
- `MoneyField` nominal — paling menonjol setelah tanggal.
- Catatan (opsional).
- Section `Alokasi`:
  - Tombol teks `Isi otomatis (FIFO)`.
  - Hanya **Kewajiban** dengan `sisa > 0`; saat edit, tetap tampilkan yang sudah dialokasikan.
  - Setiap baris: `Periode N`, `Sisa Rp ...`, `MoneyField` alokasi.
  - Ringkasan: `Total dialokasikan` dan `Sisa belum dialokasikan`.
  - Kosong = FIFO otomatis; isi manual = validasi total ≤ nominal.
- Tombol simpan full width; error inline.
- Setelah sukses: pop + SnackBar `Pembayaran tersimpan`.

### 5.6 Riwayat Kewajiban

- AppBar `Riwayat Kewajiban`.
- Filter chips: `Semua`, `Belum Lunas`, `Lunas`.
- Kartu per **Kewajiban**:
  - `Periode N` + `StatusChip`
  - rentang tanggal
  - `Jatuh tempo`
  - `Nominal` dan `Sisa`
  - expandable `Detail`:
    - daftar **Penyesuaian** (tipe, nominal, alasan)
    - aksi edit/hapus per penyesuaian
    - tombol `Tambah Penyesuaian`
- Empty state: `Belum ada Kewajiban` + CTA sesuai konteks.
- Dialog penyesuaian: tipe (SegmentedButton), nominal (`MoneyField`), alasan (wajib), catatan (opsional), tanggal.

### 5.7 Riwayat Pembayaran

- AppBar `Riwayat Pembayaran` + FAB `Catat Pembayaran`.
- Kartu per **Pembayaran**:
  - tanggal
  - nominal besar
  - `Teralokasi` dan `Sisa`
  - catatan jika ada
  - expandable rincian **Alokasi** per **Kewajiban**
  - aksi: `Edit`, `Hapus`, dan `Alokasikan sisa` jika sisa > 0.
- Hapus memakai `ConfirmDialog`.
- Empty state: `Belum ada Pembayaran` + CTA `Catat Pembayaran`.

### 5.8 Pengaturan

Section:

1. **Perjanjian**
   - status (`Aktif` / `Nonaktif`)
   - tanggal mulai, tanggal berakhir (jika nonaktif), tarif
   - `Ubah Tarif` (date picker + `MoneyField`)
   - `Nonaktifkan Perjanjian` (date picker + konfirmasi)
   - saat nonaktif: status + tanggal berakhir, aksi di-disable.
2. **Pengingat**
   - `Switch` aktif
   - `ListTile` jam → `showTimePicker`
   - simpan langsung (tidak perlu dialog teks)
3. **Data**
   - `Ekspor Backup` → `file_picker.saveFile` (JSON)
   - `Impor Backup` → `file_picker.pickFiles` (JSON) + dialog ringkasan + konfirmasi replace-all
4. **Tentang** (opsional): versi app.

## 6. State Matrix

| Layar | Loading | Empty | Error | Success |
|---|---|---|---|---|
| Beranda | `LoadingView` | `EmptyState` setup | `ErrorRetry` | SnackBar setelah aksi |
| Kewajiban | `LoadingView` | `EmptyState` + CTA | `ErrorRetry` | SnackBar |
| Pembayaran | `LoadingView` | `EmptyState` + CTA | `ErrorRetry` | SnackBar |
| Pengaturan | `LoadingView` | — | inline error | SnackBar |

## 7. Aksesibilitas

- Semua target sentuh ≥ 48×48.
- `StatusChip` punya `Semantics(label: 'Status: Lunas')`.
- Jangan mengandalkan warna saja; teks status selalu ada.
- Kontras teks minimal 4.5:1.
- Dukung text scaling tanpa overflow; hindari `SizedBox` tinggi tetap untuk teks.
- Ikon dekoratif memakai `excludeFromSemantics`.

## 8. Yang Dihindari

- Gradient dan glassmorphism berlebihan.
- Lebih dari 4 ukuran font.
- Spacing acak di luar grid 4/8.
- CTA utama di luar thumb zone.
- Empty state tanpa arahan.
- Warna status hardcoded hijau/kuning/merah.
- Menampilkan istilah `invoice`, `transaksi`, `cicilan` di UI.
