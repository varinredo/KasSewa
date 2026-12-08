# KasSewa Design System

> Dokumen desain **target** untuk KasSewa: aplikasi Flutter offline untuk mencatat Perjanjian Sewa, Kewajiban, Pembayaran, Alokasi, Penyesuaian, dan Servis mobil pribadi untuk kerja.
>
> Dokumen ini **bukan laporan implementasi**. Kalau kode belum sesuai, itu gap yang harus ditutup, bukan pengecualian terhadap aturan.
>
> Karakter: **tenang + premium**. Tenang dalam warna dan kepadatan; premium dalam spasi, tipografi, hierarki, dan momen.

---

## 1. Cara Memakai Dokumen Ini

Dokumen ini dibaca oleh manusia dan agent. Agent wajib memperlakukan setiap aturan sebagai instruksi eksekusi, bukan inspirasi.

**Kata kunci**

| Kata | Arti |
|---|---|
| **MUST / WAJIB** | Tidak boleh dilanggar. |
| **MUST NOT / DILARANG** | Tidak boleh dilakukan sama sekali. |
| **SHOULD / DEFAULT** | Ikuti kecuali ada alasan kuat; alasan ditulis di PR. |
| **BOLEH** | Pilihan bebas selama tidak melanggar aturan lain. |

**Format ID**: `AREA-NN`, contoh `COL-03`, `SCR-12`, `CPY-07`. ID stabil: jangan renumber aturan lama; aturan baru memakai nomor berikutnya.

**Prioritas saat konflik**

1. `A11Y` selalu menang.
2. `CPY` (istilah dan format) menang atas `SCR` dan `CMP`.
3. Aturan yang lebih spesifik menang atas aturan umum.
4. `PRN` dipakai untuk memutuskan saat belum ada aturan spesifik.

**Peta cepat**

| Prefix | Isi |
|---|---|
| `DOC` | Aturan tentang dokumen ini |
| `PRN` | Prinsip produk |
| `COL` | Warna |
| `TYP` | Tipografi |
| `SPC` | Spacing dan layout |
| `VIS` | Bentuk, elevasi, ikon, ilustrasi |
| `MOT` | Motion dan feedback |
| `CMP` | Komponen |
| `NAV` | Navigasi dan IA |
| `SCR` | Layar dan state |
| `CPY` | Copy dan format data |
| `A11Y` | Aksesibilitas |
| `AST` | Aset brand dan ikon aplikasi |
| `CHK` | Checklist verifikasi |

**Aturan**

- **DOC-01** Dokumen ini normatif untuk semua perubahan UI di `lib/ui/`.
- **DOC-02** Setiap aturan yang relevan dirujuk di PR atau kode, minimal lewat ID.
- **DOC-03** Penyimpangan wajib ditulis di PR: aturan yang dilanggar, alasan, dan dampaknya.
- **DOC-04** Jangan menambah status implementasi ke aturan. Dokumen ini target.
- **DOC-05** Setiap PR UI wajib lulus checklist §9 dan `sh scripts/check.sh`.
- **DOC-06** Istilah domain mengikuti `GLOSSARY.md`; label UI mengikuti §7.4. Alias UI tidak boleh bocor ke kode domain.
- **DOC-07** Setiap baris checklist §9 berlabel tepat satu: `Script` atau `Review`. Pemeriksaan deterministik wajib `Script`; `Review` hanya untuk judgement visual atau manual.

---

## 2. Prinsip KasSewa

KasSewa dipakai saat orang sedang menghitung uang dan mengurus mobil. Desain harus membuat keputusan terasa jelas, bukan ramai.

- **PRN-01 Nominal adalah raja.** Angka terpenting di setiap layar tampil paling besar dan paling tenang. Label tidak boleh mengalahkan nilai.
- **PRN-02 Satu aksi utama per layar.** Beranda → tinjau. Pembayaran → catat. Tagihan → sesuaikan. Servis → catat servis.
- **PRN-03 Status selalu eksplisit.** Selalu teks + warna: `Belum Bayar`, `Sebagian`, `Lunas`. Warna tidak pernah berdiri sendiri.
- **PRN-04 Uang dan data hilang butuh konfirmasi.** Hapus Pembayaran, hapus Penyesuaian, nonaktifkan Sewa, dan impor backup selalu memakai dialog konfirmasi yang menyebut nominal dan konsekuensinya.
- **PRN-05 Tenang tapi hidup.** Premium dicapai lewat spasi lega, tipografi yang presisi, satu momen per layar, dan motion yang menjelaskan. Bukan gradien, glassmorphism, atau dekorasi.
- **PRN-06 Offline-first.** Tidak ada state jaringan palsu, skeleton kosong, atau loading yang menunggu server. Semua data lokal.
- **PRN-07 Progresif.** Informasi penting langsung terlihat; detail di balik satu tap. Jangan sembunyikan angka kunci di balik expand.
- **PRN-08 Mobile-first, aman di tablet.** Konten dibatasi `600`; bottom navigation tetap full width.
- **PRN-09 Konsisten lebih penting daripada kreatif.** Satu pola untuk kartu, satu pola untuk form, satu pola untuk konfirmasi.

---

## 3. Design Tokens

Semua token warna, teks, spasi, radius, dan motion berasal dari `ThemeData` atau `lib/ui/core/tokens.dart`. Widget tidak menetapkan nilai mentah.

### 3.1 Warna

Identitas: teal `#006A60` sebagai signature, tetap dipertahankan. Skema lengkap di-generate dari seed teal; nilai di tabel menimpa hasil generate untuk peran yang jelas.

| Peran | Light | Dark | Pemakaian |
|---|---|---|---|
| `primary` | `#006A60` | `#4FD8C4` | aksi utama, status Lunas, progress terisi |
| `onPrimary` | `#FFFFFF` | `#003731` | teks di atas primary |
| `primaryContainer` | `#9FF2E4` | `#005048` | highlight lembut, badge tab aktif |
| `onPrimaryContainer` | `#00201C` | `#9FF2E4` | teks di primaryContainer |
| `tertiary` | `#456179` | `#ADCAE6` | status Sebagian |
| `tertiaryContainer` | `#C8E6FF` | `#294B61` | belum dipakai UI |
| `error` | `#BA1A1A` | `#FFB4AB` | Belum Bayar, Tunggakan, aksi destruktif |
| `errorContainer` | `#FFDAD6` | `#93000A` | belum dipakai UI |
| `surface` | `#F5FAF7` | `#0E1513` | latar layar |
| `surfaceContainerLowest` | `#FFFFFF` | `#090F0D` | input, sheet |
| `surfaceContainerLow` | `#FFFFFF` | `#171D1B` | kartu |
| `surfaceContainer` | `#EFF5F1` | `#1A211F` | navigation bar |
| `surfaceContainerHigh` | `#E9EFEB` | `#252B29` | dialog, bottom sheet |
| `surfaceContainerHighest` | `#DEE4E0` | `#303734` | track progress, chip netral |
| `onSurface` | `#171D1B` | `#DEE4E0` | teks utama |
| `onSurfaceVariant` | `#3F4946` | `#BEC9C5` | teks sekunder |
| `outline` | `#6F7975` | `#89938F` | border kuat |
| `outlineVariant` | `#BEC9C5` | `#3F4946` | border tipis |
| `inverseSurface` | `#2B3230` | `#DEE4E0` | snackbar |
| `onInverseSurface` | `#ECF2EE` | `#2B3230` | teks snackbar |

**Aturan warna**

- **COL-01** Widget hanya memakai `Theme.of(context).colorScheme`. Dilarang `Colors.*`, `Color(0x...)`, `Color.fromARGB`, atau `Color.fromRGBO` di `lib/ui/` selain `app_theme.dart`.
- **COL-02** `primary` = aksi utama dan status `Lunas`. `tertiary` = status `Sebagian`. `error` = `Belum Bayar`, `Tunggakan`, dan aksi destruktif. Jangan menukar peran ini.
- **COL-03** Warna tidak pernah satu-satunya pembawa makna. Selalu ada teks status atau ikon.
- **COL-04** Permukaan bertingkat: scaffold `surface`; kartu `surfaceContainerLow`; dialog/sheet `surfaceContainerHigh`; input `surfaceContainerLowest`.
- **COL-05** Komposisi 60/30/10: 60% surface netral, 30% teks dan elemen gelap, 10% aksen teal.
- **COL-06** Dark mode setara dengan light mode, bukan inversi otomatis. Semua layar diuji di kedua mode.
- **COL-07** Teal tidak dipakai sebagai latar teks panjang. Teal hanya aksen, hero, atau field ikon.
- **COL-08** Chip status memakai warna peran dengan alpha `0.12` sebagai latar dan warna penuh untuk teks. `*Container` bukan latar chip status.
- **COL-09** Mode tema mengikuti sistem (`ThemeMode.system`). Tidak ada kontrol tema di Pengaturan.
- **COL-10** Widget di `lib/ui/` dilarang memakai role warna di luar tabel §3.1. Override tema di `app_theme.dart` boleh memakai role turunan untuk kebutuhan internal komponen Material.

### 3.2 Tipografi

Satu family: **Manrope**, di-bundle dari `assets/fonts/` dan terdaftar di `pubspec.yaml`. Maksimal **4 peran teks** dan **2 weight**: `w400` regular dan `w600` semibold.

| Peran | Style | Weight | Contoh |
|---|---|---|---|
| Hero | `headlineMedium` 28 | 600 | `Rp 600.000` di hero/total/form nominal |
| Judul | `titleMedium` 16 | 600 | `Periode berjalan`, `Rincian Pembayaran` |
| Body | `bodyMedium` 14 | 400 | keterangan, tanggal, baris label–nilai |
| Label | `labelSmall` 11 | 600 | chip status, caption, unit |

**Pemetaan komponen → role**

| Komponen | Role | Weight |
|---|---|---|
| Judul AppBar | `titleMedium` | `w600` |
| Label tombol | `bodyMedium` | `w600` |
| Label NavigationBar | `labelSmall` | `w600` |
| Teks input dan nilai field | `bodyMedium` | `w400` |
| Judul dialog | `titleMedium` | `w600` |
| Chip status | `labelSmall` | `w600` |
| `MoneyText` hero | `headlineMedium` | `w600` |
| Body dan keterangan | `bodyMedium` | `w400` |

**Aturan tipografi**

- **TYP-01** Hanya empat role di atas yang boleh dipakai: `headlineMedium`, `titleMedium`, `bodyMedium`, `labelSmall`. Role lain dilarang.
- **TYP-02** Hanya dua weight: `w400` dan `w600`. Jangan memakai `w500`, `w700`, atau `bold`.
- **TYP-03** Semua angka uang, jumlah periode, dan persentase memakai `AppTypography.tabularFigures(...)`.
- **TYP-04** Dilarang `fontSize:` manual. Ukuran hanya dari `textTheme`.
- **TYP-05** `headlineMedium` maksimal satu kali per layar: total layar, saldo, atau nominal form. Bukan untuk setiap kartu dalam daftar.
- **TYP-06** `fontFamily` hanya ditetapkan di `app_theme.dart`; widget tidak boleh menetapkan font family.
- **TYP-07** Jangan memakai huruf kapital penuh untuk kalimat. Uppercase hanya boleh untuk label pendek maksimal 2 kata.
- **TYP-08** Teks nominal tidak boleh terpotong dengan ellipsis. Kalau tidak muat, turunkan role atau ubah layout.
- **TYP-09** Pemetaan komponen → role di atas wajib. Override tema di `app_theme.dart` yang menyesuaikan komponen Material agar mematuhinya.

### 3.3 Spacing & Layout

Grid 4/8. Token dari `AppSpacing`.

| Token | Nilai | Pemakaian |
|---|---|---|
| `xs` | 4 | gap ikon–teks, padding chip |
| `sm` | 8 | gap antar baris terkait |
| `md` | 12 | padding internal kecil |
| `lg` | 16 | padding layar dan kartu |
| `xl` | 24 | jarak antar section |
| `xxl` | 32 | jarak sebelum aksi utama / hero |

**Aturan layout**

- **SPC-01** Hanya token `AppSpacing`. Angka spacing mentah dilarang, termasuk di `EdgeInsets` dan `SizedBox`; `EdgeInsets.all(AppSpacing.lg)` dan sejenisnya boleh.
- **SPC-02** Padding layar `lg`; padding kartu `lg`; jarak antar section `xl`; jarak sebelum aksi utama `xxl`.
- **SPC-03** Konten dibatasi `ContentWidth.maxWidth = 600`. Bottom navigation full width.
- **SPC-04** Target sentuh minimal `48×48`.
- **SPC-05** Jarak menunjukkan hubungan: elemen terkait `sm`, grup berbeda `xl`.
- **SPC-06** Dilarang kartu di dalam kartu. Satu level `SectionCard` saja.
- **SPC-07** Layar dengan keyboard memakai `resizeToAvoidBottomInset` dan area scroll; tombol simpan tidak boleh tertutup keyboard.

### 3.4 Radius, Elevasi, dan Permukaan

| Elemen | Radius | Elevasi |
|---|---|---|
| Kartu | 12 | 1 |
| Dialog / sheet | 16 | default |
| Date/time picker | 16 | default |
| Tombol | 12 | 0 |
| FAB | 12 | 2 |
| Input | 12 | 0 |
| Chip | pill (999) | 0 |
| NavigationBar indicator | pill (999) | 0 |
| SnackBar | 12 | 0 |
| Checkbox | 4 | 0 |
| Switch dan badge | pill (999) | 0 |

`4` pada checkbox adalah `AppRadius.control`.

- **VIS-01** Radius hanya dari `AppRadius`. Dilarang radius angka mentah.
- **VIS-02** Elevasi maksimal 2. Kedalaman terutama lewat warna permukaan, bukan bayangan.
- **VIS-03** Dilarang gradien dekoratif dan glassmorphism. Hero memakai bidang warna penuh.
- **VIS-04** Border tipis `outlineVariant` boleh dipakai sebagai pemisah; jangan menggabung border tebal dan shadow.
- **VIS-05** Ilustrasi hanya di onboarding, empty state, dan momen sukses. Gaya: line duotone teal, sudut membulat, detail minimal.

### 3.5 Ikon

- **VIS-06** Ikon UI memakai **Material Symbols Rounded**. Ukuran `20` untuk inline, `24` untuk aksi dan navigasi.
- **VIS-07** Ikon dekoratif wajib dibungkus `ExcludeSemantics`. Ikon yang bisa ditekan wajib punya `tooltip` atau `Semantics(label:)`.
- **VIS-08** Jangan mencampur ikon filled dan outlined dalam satu konteks. Navigasi boleh memakai filled untuk state selected.
- **VIS-09** Ikon domain: mobil untuk Sewa, koin untuk Pembayaran, kalender untuk Periode, kunci pas untuk Servis, dokumen untuk Tagihan.

### 3.6 Motion

- **MOT-01** Perubahan status memakai `AnimatedSwitcher` 200 ms.
- **MOT-02** Expand/collapse memakai `AnimatedSize` 220 ms, `Curves.easeOutCubic`.
- **MOT-03** Motion hanya untuk menjelaskan perubahan: muncul, berpindah, berhasil. Dilarang animasi loop dekoratif.
- **MOT-04** Hormati `MediaQuery.disableAnimations`; jika aktif, semua durasi menjadi nol.
- **MOT-05** SnackBar sukses: ikon centang, teks, durasi 3 detik. SnackBar error tanpa ikon centang dan memakai durasi default.
- **MOT-06** Momen sukses (simpan Pembayaran, simpan Servis) boleh memakai haptic ringan (`HapticFeedback.lightImpact`) setelah data tersimpan.
- **MOT-07** Transisi halaman memakai default Material 3. Jangan membuat transisi custom tanpa aturan `MOT` baru.

### 3.7 Ikon Aplikasi & Aset Brand

- **AST-01** Ikon aplikasi: bidang teal `#006A60`, foreground krem `#F5FAF7`, simbol mobil + koin rupiah.
- **AST-02** Wajib adaptive icon Android: background solid, foreground di safe zone `66/108`, dan layer `monochrome` untuk themed icon Android 13+.
- **AST-03** Dilarang memakai logo Flutter atau ikon default framework di launcher, splash, atau aset brand.
- **AST-04** Aset sumber disimpan di `assets/branding/`; hasil generate Android di `android/app/src/main/res/mipmap-*/`; lisensi ikon dicatat di `assets/branding/LICENSES.md`.
- **AST-05** Ikon harus terbaca pada `48dp`: tidak ada detail lebih tipis dari `2dp` pada ukuran itu.
- **AST-06** Teks tidak boleh menjadi bagian dari ikon aplikasi.
- **AST-07** Layer monochrome hanya satu warna dan tidak memakai fill bertumpuk.

---

## 4. Komponen Bersama

Semua komponen hidup di `lib/ui/core/widgets/`. Komponen domain boleh berada di `lib/ui/features/<area>/` selama hanya dipakai area itu.

### 4.1 Primitif

| Komponen | Kontrak |
|---|---|
| `MoneyText` | Menampilkan `formatRupiah`, tabular figures, tanpa input. Varian `hero` hanya untuk satu per layar. Menerima label konteks untuk pembaca layar, mis. `Sisa Rp 250.000`. |
| `StatusChip` | Status Kewajiban → teks + warna peran. Wajib `Semantics(label: 'Status: <label>')`. |
| `SectionCard` | Judul opsional + child, padding `lg`, radius 12, elevasi 1. Satu level saja. |
| `StatTile` | Label `labelSmall`, nilai tabular, caption opsional. Dipakai horizontal maksimal 3. |
| `MoneyField` | Input nominal ribuan; nilai internal integer rupiah; maks 9 digit; input hanya digit dan tempel dinormalisasi; validator wajib > 0. |
| `DateField` | `ListTile` dengan tanggal terformat dan ikon kalender. |
| `TimeField` | `ListTile` dengan jam `HH:mm` dan ikon jam. |
| `FotoBuktiField` | Maks 3 foto, thumbnail 64, hapus sebelum simpan; sumber kamera/galeri lewat bottom sheet; resize sisi terpanjang 1600 px, JPEG 80, strip EXIF. Dipakai di Pembayaran, Penyesuaian, dan Servis. |
| `FilterChip` | Satu pilihan filter; state selected memakai `primaryContainer`; semantics bawaan Material. |
| `ProgressRing` / `ProgressBar` | Menampilkan proporsi dialokasikan/jatuh tempo dengan label persen. `ProgressBar` di Beranda; `ProgressRing` di detail Tagihan. |

### 4.2 Feedback

| Komponen | Kontrak |
|---|---|
| `LoadingView` | Spinner + teks opsional. Tidak pernah menutup layar selamanya. |
| `EmptyState` | Ikon, judul, deskripsi, CTA kontekstual. Wajib ada CTA kecuali state filter kosong (CTA reset). |
| `ErrorRetry` | Pesan ramah + tombol `Coba lagi`; detail teknis hanya mode debug. |
| `ConfirmDialog` | Judul, konsekuensi, `Batal` + aksi konfirmasi. Aksi destruktif memakai `error`. |
| `InlineError` | Teks error `bodyMedium` warna `error` di atas tombol simpan. |
| `SuccessSnackBar` | Ikon centang + teks + 3 detik (lihat `MOT-05`). |

### 4.3 Domain

| Komponen | Kontrak |
|---|---|
| `KewajibanCard` | Periode, status, rentang, jatuh tempo, nominal, sisa, expand detail, aksi Penyesuaian. |
| `PembayaranCard` | Tanggal, nominal, teralokasi, sisa, expand rincian, aksi Edit/Hapus/Bagikan sisa. |
| `ServisCard` | Jenis, tanggal, biaya, indikator keterkaitan ke Periode. |
| `AlokasiEditor` | Daftar Tagihan terbuka + input alokasi + ringkasan total/sisa. |
| `PenyesuaianDialog` | Tipe, nominal, alasan wajib, catatan, tanggal, foto. |
| `UbahTarifDialog` | Tarif baru + tanggal berlaku + preview dampak per Periode. |
| `EditSewaDialog` | Identitas mobil, pemberi sewa, catatan; tanpa tanggal mulai dan tarif. |
| `ImportBackupDialog` | Ringkasan isi backup + konfirmasi replace-all. |

### 4.4 Aturan komponen

- **CMP-01** Setiap komponen interaktif wajib punya state: default, pressed, disabled, loading, dan error bila relevan.
- **CMP-02** Tombol destruktif memakai warna `error` dan wajib lewat `ConfirmDialog`.
- **CMP-03** `EmptyState` wajib punya CTA kontekstual. Untuk hasil filter kosong, CTA = `Reset filter`.
- **CMP-04** `ErrorRetry` menampilkan pesan ramah; detail teknis hanya di debug.
- **CMP-05** `LoadingView` hanya untuk pemuatan awal. Refresh memakai `RefreshIndicator`, bukan loading penuh.
- **CMP-06** `MoneyField` menyimpan integer rupiah, menampilkan ribuan, menolak nol atau negatif, maksimum 9 digit, hanya menerima digit, dan menormalisasi hasil tempel.
- **CMP-07** `StatusChip` wajib teks dan `Semantics`. Larang chip yang hanya warna.
- **CMP-08** `SectionCard` maksimal satu level. Kartu di dalam kartu dilarang.
- **CMP-09** Baris kartu yang bisa di-expand punya affordance jelas (`Detail ▾` / `Tutup ▴`) dan area tap minimal 48.
- **CMP-10** Maksimal tiga aksi terlihat per item. Aksi lain masuk overflow menu.
- **CMP-11** Dialog: judul pertanyaan, isi konsekuensi, `Batal`, dan aksi konfirmasi. Aksi destruktif di kanan dan berwarna `error`.
- **CMP-12** Angka di kartu rata kanan atau sejajar kolom dengan tabular figures.
- **CMP-13** SnackBar sukses memakai `SuccessSnackBar`; jangan menulis SnackBar manual.
- **CMP-14** Form memakai label persisten, error inline di atas tombol simpan, dan tombol simpan full width.
- **CMP-15** Setiap komponen baru wajib punya widget test untuk state default, empty/error, dan disabled.
- **CMP-16** Komponen Material 3 dipakai langsung. Penyesuaian warna, teks, radius, dan padding dilakukan lewat tema di `app_theme.dart`, bukan wrapper atau style ad hoc per widget.
- **CMP-17** Catatan tidak dibatasi panjangnya; kartu memakai maxLines dan expand untuk membaca utuh.

---

## 5. Navigasi & Arsitektur Informasi

```
AppShell (NavigationBar 5 tab)
├─ Beranda        home_outlined          ringkasan + aksi cepat
├─ Tagihan        receipt_long_outlined  daftar Kewajiban + Penyesuaian
├─ Pembayaran     payments_outlined      riwayat + FAB Catat Pembayaran
├─ Servis         build_outlined         Catatan Servis + FAB Catat Servis
└─ Pengaturan     settings_outlined      Sewa, pengingat, data, tentang

Push di atas tab (bukan tab baru):
├─ Onboarding / Buat Sewa (first run)
├─ Catat / Edit Pembayaran
├─ Catat / Edit Servis
├─ Detail Servis
├─ Dialog Penyesuaian
├─ Dialog Ubah Tarif
└─ Dialog Impor Backup
```

- **NAV-01** Lima tab dan urutannya tetap: Beranda, Tagihan, Pembayaran, Servis, Pengaturan.
- **NAV-02** Tab `Pembayaran` berada di tengah dan menjadi aksi utama aplikasi.
- **NAV-03** FAB kontekstual per tab: `Pembayaran` → `Catat Pembayaran`; `Servis` → `Catat Servis`. Tidak ada FAB di tab lain. Tidak ada tombol `+` di AppBar.
- **NAV-04** Detail, edit, dan sheet selalu push di atas tab. Jangan menambah tab untuk form.
- **NAV-05** Tab di-recreate saat switch agar data segar; jangan mempertahankan state lama diam-diam. Konsekuensi yang diterima: posisi scroll dan filter per tab ikut reset.
- **NAV-06** Judul AppBar tab root sama dengan label tab, kecuali Beranda memakai `KasSewa`. Detail memakai judul aksi: `Catat Pembayaran`, `Detail Servis`.
- **NAV-07** Tidak ada drawer dan tidak ada bottom navigation bertingkat.
- **NAV-08** Tab `Tagihan` menampilkan dot badge tanpa angka bila ada Tunggakan. Tidak ada badge di tab lain.
- **NAV-09** Tombol back dari root tab mengikuti perilaku platform (keluar aplikasi), bukan pindah tab.
- **NAV-10** Konten dibatasi `600`; navigation bar full width. Di tablet, konten tetap di tengah.

---

## 6. Layar & State

Setiap layar wajib punya: tujuan, wireframe, anatomi, aksi, copy, dan tabel state. Tabel state §6.9 hanya ringkasan; tabel state per layar tetap wajib, dan state yang tidak tercantum di tabel layar berarti tidak berlaku. State minimum: **loading**, **empty**, **error**, **success**.

### 6.1 Onboarding

Tujuan: membuat Perjanjian Sewa pertama tanpa membuat pengguna kewalahan. Tiga langkah dengan progress.

```
┌──────────────────────────┐
│ ● ○ ○              Lewati│
│                          │
│      [ilustrasi]         │
│                          │
│   Sewa mobilmu          │
│   Isi data dasar dulu.   │
│                          │
│   Tanggal mulai *        │
│   12 Nov 2026       ▸    │
│   Identitas mobil        │
│   [ B 1234 XYZ       ]   │
│   Pemberi sewa           │
│   [ Nama             ]   │
│                          │
│   [     Lanjut      ]    │
└──────────────────────────┘
```

| Langkah | Isi | CTA |
|---|---|---|
| 1. Sewa | tanggal mulai, identitas mobil (opsional), pemberi sewa (opsional) | `Lanjut` |
| 2. Tarif | tarif per Periode (default `Rp 600.000`), ringkasan tanggal 7 hari pertama | `Lanjut` |
| 3. Pengingat | switch pengingat, jam | `Mulai` |

- **SCR-01** Progress ditampilkan sebagai tiga titik; langkah aktif memakai `primary`.
- **SCR-02** `Lewati` hanya muncul di langkah 3 dan mematikan pengingat.
- **SCR-03** Izin notifikasi ditolak: tampilkan pesan inline dan tetap izinkan selesai dengan pengingat nonaktif.
- **SCR-04** Validasi tanggal mulai dan tarif di langkah yang sama; error inline di atas CTA. Tanggal mulai tidak boleh di masa depan.
- **SCR-05** Setelah selesai, masuk ke Beranda aktif dan tampilkan SnackBar sukses.
- **SCR-59** Tidak ada data yang tersimpan sebelum `Mulai`. Back di tengah onboarding meminta konfirmasi buang.
- **SCR-61** Bila tanggal mulai di masa lalu, tampilkan preview `N Periode · total Rp X` sebelum `Mulai`.

**Anatomi**: progress tiga titik + `Lewati` (langkah 3) → ilustrasi → judul/subjudul → field langkah → error inline → CTA full width.

**Aksi**: isi field; date/time picker; `Lanjut`/`Mulai`; `Lewati` (langkah 3); back dengan konfirmasi buang.

**Copy**: langkah 1 `Sewa mobilmu` / `Isi data dasar dulu.`; langkah 2 `Tarif sewa` / `Tarif per Periode`; langkah 3 `Pengingat` / `Ingatkan saat Tagihan jatuh tempo.`; CTA `Lanjut`/`Mulai`; error `Tanggal mulai wajib diisi.`, `Tanggal mulai tidak boleh di masa depan.`, `Tarif harus lebih dari 0.`; izin `Izin notifikasi ditolak. Pengingat dinonaktifkan.`; buang `Buang pengisian?` / `Data belum tersimpan.` / `Batal`, `Buang`.

**State**:

| State | Tampilan |
|---|---|
| Default | Langkah 1, CTA `Lanjut`. |
| Validasi | Error inline di atas CTA; tetap di langkah yang sama. |
| Izin ditolak | Pesan inline; selesai tetap boleh dengan pengingat nonaktif. |
| Menyimpan | CTA disabled + spinner. |
| Sukses | Beranda aktif + SnackBar `Sewa dibuat`. |

### 6.2 Beranda

Tujuan: menjawab "apa status saya sekarang?" dalam satu pandangan.

**Aktif**

```
┌──────────────────────────┐
│ KasSewa                  │
│                          │
│ ┌──────────────────────┐ │
│ │ Periode berjalan Lunas│ │
│ │ Rp 600.000           │ │
│ │ Sisa Rp 0            │ │
│ │ Jatuh tempo 13 Des   │ │
│ │ ████████████░  100%  │ │
│ └──────────────────────┘ │
│ ┌──────────────────────┐ │
│ │ Tunggakan            │ │
│ │ Rp 1.200.000         │ │
│ │ 2 Periode belum lunas│ │
│ └──────────────────────┘ │
│ ┌──────────────────────┐ │
│ │ Sewa                 │ │
│ │ Mobil · Pemberi      │ │
│ │ Rp 600.000 / Periode │ │
│ │ Mulai 12 Nov 2026    │ │
│ └──────────────────────┘ │
│ [   Catat Pembayaran   ] │
│                          │
│ Beranda  Tagihan  Bayar  │
└──────────────────────────┘
```

- **SCR-06** Hero Periode berjalan wajib memuat: status, nominal jatuh tempo, sisa, jatuh tempo, progress dialokasikan/jatuh tempo. Hanya nominal Periode berjalan yang memakai `headlineMedium`; kartu Tunggakan memakai `titleMedium` + warna `error`.
- **SCR-07** Progress bar memakai `primary`; track `surfaceContainerHighest`; label persen tabular. Bila total jatuh tempo nol, progress ditampilkan `100%`.
- **SCR-08** Kartu Tunggakan memakai `error` hanya bila `> 0`. Bila `0`, tampil netral dengan ikon centang dan teks `Tidak ada Tunggakan`.
- **SCR-09** Aksi cepat: satu `FilledButton` full width `Catat Pembayaran`. Tidak ada tombol shortcut lain; navigasi cukup lewat `NavigationBar`.
- **SCR-10** Beranda tidak menampilkan daftar Penyesuaian atau rincian Alokasi; itu tugas tab lain.

**Anatomi**: AppBar `KasSewa` → hero Periode berjalan → kartu Tunggakan → kartu Sewa → `Catat Pembayaran`.

**Aksi**: `Catat Pembayaran`; pindah tab lewat `NavigationBar`.

**Copy**: `Periode berjalan`; `Sisa`; `Jatuh tempo`; `Tunggakan`; `Tidak ada Tunggakan`; `Sewa`; `Rp X / Periode`; `Mulai <tanggal>`; `Catat Pembayaran`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView` sampai dashboard siap. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Hero Lunas | Status `Lunas`, progress `100%`. |
| Hero Sebagian | Status `Sebagian`, sisa > 0, progress sesuai alokasi. |
| Tunggakan > 0 | Kartu `error` dengan total dan jumlah Periode. |
| Tunggakan 0 | Kartu netral, ikon centang, `Tidak ada Tunggakan`. |

**Nonaktif**

- **SCR-11** Hero `Sewa Nonaktif` + rentang tanggal, tiga `StatTile` (jumlah Periode, total dibayar, total Tunggakan), dan dua tombol riwayat: `Lihat Tagihan` dan `Lihat Pembayaran`. Bila Tunggakan > 0, tampilkan `Lunasi Tunggakan` yang membuka form Pembayaran. Tidak ada tombol membuat Sewa baru.

```
┌──────────────────────────┐
│ KasSewa                  │
│ ┌──────────────────────┐ │
│ │ Sewa Nonaktif        │ │
│ │ 12 Nov – 10 Jan 2027 │ │
│ └──────────────────────┘ │
│ [Periode] [Dibayar] [Tunggakan]
│ [Lihat Tagihan] [Lihat Pembayaran]
│ [   Lunasi Tunggakan   ]  │
└──────────────────────────┘
```

**Anatomi**: AppBar `KasSewa` → hero status + rentang → tiga `StatTile` → dua tombol riwayat → `Lunasi Tunggakan` (bila perlu).

**Aksi**: `Lihat Tagihan`; `Lihat Pembayaran`; `Lunasi Tunggakan`.

**Copy**: `Sewa Nonaktif`; `Periode`, `Dibayar`, `Tunggakan`; `Lihat Tagihan`, `Lihat Pembayaran`, `Lunasi Tunggakan`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView`. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Tunggakan > 0 | Tombol `Lunasi Tunggakan` tampil. |
| Tunggakan 0 | Tombol `Lunasi Tunggakan` disembunyikan. |

**Butuh setup**

- **SCR-12** `EmptyState` dengan judul `Belum ada Sewa`, deskripsi satu kalimat, dan CTA `Buat Sewa` yang membuka onboarding.

```
┌──────────────────────────┐
│ KasSewa                  │
│                          │
│        [ilustrasi]       │
│      Belum ada Sewa      │
│  Buat Sewa pertamamu.    │
│      [  Buat Sewa  ]     │
└──────────────────────────┘
```

**Anatomi**: AppBar `KasSewa` → `EmptyState` (ikon, judul, deskripsi, CTA).

**Aksi**: `Buat Sewa` membuka onboarding.

**Copy**: `Belum ada Sewa`; `Buat Sewa pertamamu untuk mulai mencatat Tagihan dan Pembayaran.`; `Buat Sewa`.

**State**: default = empty; sukses = onboarding ditutup dan Beranda aktif; error tidak ada di layar ini.

### 6.3 Kewajiban

Tujuan: meninjau Tagihan per Periode dan mengelola Penyesuaian.

```
┌──────────────────────────┐
│ Tagihan                  │
│ Total sisa Rp 1.800.000  │
│ [Semua] [Belum Lunas] [Lunas]
│ ┌──────────────────────┐ │
│ │ Periode 3  [Sebagian]│ │
│ │ 21–27 Des · JT 27 Des│ │
│ │ Nominal Rp 600.000   │ │
│ │ Sisa    Rp 250.000   │ │
│ │ [Detail ▾] [+ Sesuaikan]
│ │  ├ Potongan   Rp 50.000
│ │  │  Servis AC     [✎][🗑]
│ │  └ Biaya tambah Rp 20.000
│ └──────────────────────┘ │
└──────────────────────────┘
```

- **SCR-13** Header menampilkan `Total sisa` dari seluruh Tagihan, tabular.
- **SCR-14** Filter: `Semua`, `Belum Lunas`, `Lunas`. Filter kosong menampilkan `EmptyState` dengan CTA `Reset filter`.
- **SCR-15** Kartu wajib memuat Periode, `StatusChip`, rentang tanggal, jatuh tempo, Nominal, Sisa.
- **SCR-16** Detail expand menampilkan daftar Penyesuaian: tipe (`Potongan`/`Biaya tambahan`), alasan, nominal, catatan opsional, aksi edit/hapus.
- **SCR-17** Penyesuaian memakai dialog; alasan wajib; hapus memakai `ConfirmDialog`.
- **SCR-18** Jangan menampilkan aksi Penyesuaian pada Tagihan yang tidak bisa diubah, termasuk saat Sewa Nonaktif.
- **SCR-57** Jatuh tempo satu Tagihan adalah hari terakhir Periode-nya. Tunggakan dihitung mulai H+1 setelah tanggal itu.

**Anatomi**: AppBar `Tagihan` → `Total sisa` → filter chip → daftar kartu (Periode + `StatusChip`, rentang + JT, Nominal, Sisa, `Detail`, `Sesuaikan`, isi expand Penyesuaian).

**Aksi**: pilih filter; expand/collapse; `Sesuaikan`; edit/hapus Penyesuaian; pull-to-refresh.

**Copy**: `Total sisa`; `Semua`, `Belum Lunas`, `Lunas`; `Detail`, `Tutup`; `Sesuaikan`; `Potongan`, `Biaya tambahan`; filter kosong `Tidak ada Tagihan untuk filter ini.`; `Reset filter`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView` sampai daftar siap. |
| Empty | Tanpa Sewa: `Belum ada Sewa` + `Buat Sewa`; filter kosong: pesan + `Reset filter`. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Success | Daftar tampil; SnackBar setelah Penyesuaian disimpan/dihapus. |

### 6.4 Pembayaran

Tujuan: melihat uang yang sudah dibayar, sisa Alokasi, dan memperbaiki catatan.

```
┌──────────────────────────┐
│ Pembayaran               │
│ Total dibayar Rp 4.800.000
│ ┌──────────────────────┐ │
│ │ 7 Des 2026 Rp 600.000│ │
│ │ Teralokasi Rp 600.000│ │
│ │ Sisa Rp 0            │ │
│ │ [Detail ▾] [Edit] [Hapus]
│ │  └ Periode 3  Rp 250.000
│ │    Periode 4  Rp 350.000
│ └──────────────────────┘ │
└──────────────────────────┘
```

- **SCR-19** Header menampilkan total Pembayaran, tabular.
- **SCR-20** Kartu menampilkan tanggal, nominal, teralokasi, sisa, catatan bila ada.
- **SCR-21** Detail expand menampilkan rincian per Tagihan yang diurutkan nomor Periode.
- **SCR-22** Aksi `Bagikan sisa` hanya muncul bila sisa > 0; alokasi hanya ke Tagihan yang sudah ada dengan FIFO, tanpa membuat Periode baru. Bila tidak ada Tagihan terbuka, tampilkan pesan dan sisa tetap tersimpan; SnackBar menampilkan hasil.
- **SCR-23** `Hapus` memakai `ConfirmDialog` yang menyebut tanggal, nominal, dan bahwa Alokasi ikut terhapus.
- **SCR-24** `Edit` membuka form yang sama dengan `Catat Pembayaran`, dengan data terisi. Bila nominal diperkecil di bawah total rincian, tampilkan konfirmasi yang menyebut Alokasi yang akan dipotong sebelum simpan.

**Anatomi**: AppBar `Pembayaran` → `Total dibayar` → daftar kartu (tanggal + nominal, Teralokasi, Sisa, catatan, `Detail`, `Edit`, `Hapus`, `Bagikan sisa`, rincian per Periode) → FAB `Catat Pembayaran`.

**Aksi**: `Catat Pembayaran`; `Detail`; `Edit`; `Hapus`; `Bagikan sisa` (sisa > 0); pull-to-refresh.

**Copy**: `Total dibayar`; `Teralokasi`; `Sisa`; `Detail`, `Tutup`; `Edit`, `Hapus`; `Bagikan sisa`; kosong `Belum ada Pembayaran.` + `Catat Pembayaran`; SnackBar `Sisa berhasil dibagikan.` atau `Tidak ada Tagihan terbuka.`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView`. |
| Empty | `EmptyState` + CTA `Catat Pembayaran`. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Success | Daftar tampil; SnackBar setelah edit/hapus/bagikan sisa. |

### 6.5 Catat / Edit Pembayaran

Tujuan: mencatat satu Pembayaran dan membaginya ke Tagihan terbuka.

```
┌──────────────────────────┐
│ Catat Pembayaran         │
│ Tanggal bayar            │
│ 7 Des 2026          ▸    │
│                          │
│ Nominal                  │
│ [ Rp 600.000          ]  │
│                          │
│ Catatan (opsional)       │
│ [                     ]  │
│ Foto bukti (opsional)    │
│ [+ Tambah foto]          │
│                          │
│ Rincian      Isi otomatis│
│ Periode 3  Sisa Rp 250.000
│            [ Rp 250.000 ]│
│ Periode 4  Sisa Rp 600.000
│            [ Rp 350.000 ]│
│                          │
│ Total dirinci Rp 600.000 │
│ Sisa belum dibagi Rp 0   │
│                          │
│ [  Simpan Pembayaran  ]  │
└──────────────────────────┘
```

- **SCR-25** Nominal adalah field paling menonjol setelah tanggal.
- **SCR-26** Hanya Tagihan dengan sisa > 0 yang ditampilkan; saat edit, Tagihan yang sudah punya Alokasi tetap tampil.
- **SCR-27** Kosong = FIFO otomatis. Manual = total Alokasi tidak boleh melebihi nominal dan tiap Alokasi tidak boleh melebihi sisa Tagihan tujuan; error inline.
- **SCR-65** Alokasi ganda ke Tagihan yang sama digabung menjadi satu baris saat simpan.
- **SCR-28** `Isi otomatis` mengisi FIFO hanya saat tombol ditekan dan tidak mengunci input manual; perubahan nominal tidak memicu FIFO ulang.
- **SCR-29** Ringkasan `Total dirinci` dan `Sisa belum dibagi` selalu terlihat, tabular.
- **SCR-66** Sisa belum dibagi boleh > 0 saat simpan; sisa tetap tersimpan di Pembayaran.
- **SCR-30** Bila tidak ada Tagihan terbuka, tampilkan pesan `Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.` dan tetap izinkan simpan.
- **SCR-31** Tombol simpan full width, disabled saat menyimpan, menampilkan spinner di dalam tombol.
- **SCR-32** Setelah sukses: pop + SnackBar `Pembayaran tersimpan`.
- **SCR-60** Tanggal bayar dibatasi maksimal hari ini; date picker tidak menawarkan tanggal masa depan.

**Anatomi**: AppBar `Catat Pembayaran`/`Edit Pembayaran` → `Tanggal bayar` → `Nominal` → `Catatan` → `Foto bukti` → header `Rincian` + `Isi otomatis` → baris per Tagihan → `Total dirinci`/`Sisa belum dibagi` → `Simpan Pembayaran`.

**Aksi**: date picker (≤ hari ini); input nominal; tambah/hapus foto; `Isi otomatis`; input Alokasi; simpan; back dengan konfirmasi bila ada perubahan.

**Copy**: `Tanggal bayar`; `Nominal`; `Catatan (opsional)`; `Foto bukti (opsional)`; `Tambah foto`; `Rincian`; `Isi otomatis`; `Sisa`; `Total dirinci`; `Sisa belum dibagi`; `Simpan Pembayaran`; error `Nominal harus lebih dari 0.`, `Total rincian melebihi nominal.`, `Rincian Periode N melebihi sisa Tagihan.`; kosong `Tidak ada Tagihan terbuka. Pembayaran disimpan sebagai sisa.`

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView` saat memuat daftar Tagihan. |
| Empty | Pesan tanpa Tagihan terbuka; simpan tetap aktif. |
| Error | `ErrorRetry` untuk gagal muat; error inline untuk validasi. |
| Menyimpan | Tombol disabled + spinner. |
| Success | Pop + SnackBar `Pembayaran tersimpan`. |

### 6.6 Servis

Tujuan: mencatat perawatan mobil dan, bila perlu, menambahkannya ke Tagihan Periode lewat Penyesuaian.

**Daftar**

```
┌──────────────────────────┐
│ Servis                   │
│ Total biaya Rp 1.250.000 │
│ ┌──────────────────────┐ │
│ │ Ganti oli  7 Des 2026│ │
│ │ Rp 350.000           │ │
│ │ → Periode 3          │ │
│ │ [Detail]             │ │
│ └──────────────────────┘ │
└──────────────────────────┘
```

**Form**

```
┌──────────────────────────┐
│ Catat Servis             │
│ Jenis servis *           │
│ [ Ganti oli          ]   │
│ Tanggal *                │
│ 7 Des 2026         ▸     │
│ Biaya *                  │
│ [ Rp 350.000         ]   │
│ Keterangan               │
│ [                    ]   │
│ Foto bukti               │
│ [+ Tambah foto]          │
│                          │
│ [x] Tambahkan ke Tagihan │
│     Periode 3 Rp 250.000 │
│                          │
│ [    Simpan Servis    ]  │
└──────────────────────────┘
```

- **SCR-33** Daftar Servis menampilkan jenis, tanggal, biaya, dan indikator `→ Periode N` bila terkait.
- **SCR-34** Form wajib: jenis, tanggal, biaya. Keterangan dan foto opsional.
- **SCR-35** Foto bukti maksimal 3 di setiap form (Servis, Pembayaran, Penyesuaian), thumbnail 64, bisa dihapus sebelum simpan.
- **SCR-36** Switch `Tambahkan ke Tagihan` aktif bila ada Tagihan. Pilihan Periode memakai bottom sheet yang menampilkan semua Tagihan urut nomor dengan `StatusChip`. Bila Tagihan yang dipilih sudah `Lunas`, minta konfirmasi yang menyebut status akan terbuka kembali.
- **SCR-37** Bila dikaitkan, sistem membuat Penyesuaian tipe `Biaya tambahan` dengan alasan `Servis: <jenis>`. Satu Servis menghasilkan tepat satu Penyesuaian.
- **SCR-38** Edit biaya Servis yang terkait memperbarui nominal Penyesuaian terkait. Tanggal Penyesuaian mengikuti tanggal Servis. Penyesuaian terkait tidak bisa diedit atau dihapus dari layar Kewajiban; satu-satunya jalur adalah form Servis.
- **SCR-39** Hapus Servis terkait memakai konfirmasi yang menyebut Penyesuaian ikut dihapus. Bila Tagihan sudah Lunas, status Tagihan bisa kembali `Sebagian` atau `Belum Bayar`; ini disebutkan di konfirmasi.
- **SCR-40** Detail Servis menampilkan semua field, foto, Tagihan terkait, dan aksi Edit/Hapus.

**Daftar Servis**

**Anatomi**: AppBar `Servis` → `Total biaya` → daftar kartu (jenis + tanggal, biaya, `→ Periode N`, `Detail`) → FAB `Catat Servis`.

**Aksi**: buka detail; FAB `Catat Servis`; pull-to-refresh.

**Copy**: `Total biaya`; `Detail`; `→ Periode 3`; kosong `Belum ada Servis.` + `Catat Servis`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView`. |
| Empty | `EmptyState` + CTA `Catat Servis`. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Success | Daftar tampil; SnackBar setelah simpan/hapus. |

**Form Servis**

**Anatomi**: AppBar `Catat Servis`/`Edit Servis` → `Jenis servis` → `Tanggal` → `Biaya` → `Keterangan` → `Foto bukti` → switch `Tambahkan ke Tagihan` + `Pilih Periode` → `Simpan Servis`.

**Aksi**: isi field; date picker; foto; toggle penautan; pilih Periode (bottom sheet); simpan; back dengan konfirmasi bila ada perubahan.

**Copy**: `Jenis servis`; `Tanggal`; `Biaya`; `Keterangan (opsional)`; `Foto bukti (opsional)`; `Tambah foto`; `Tambahkan ke Tagihan`; `Pilih Periode`; `Simpan Servis`; error `Jenis servis wajib diisi.`, `Biaya harus lebih dari 0.`.

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView` saat memuat daftar Tagihan. |
| Default | Switch penautan nonaktif bila tidak ada Tagihan. |
| Validasi | Error inline di atas CTA. |
| Menyimpan | Tombol disabled + spinner. |
| Success | Pop + SnackBar `Servis tersimpan`. |

**Detail Servis**

```
┌──────────────────────────┐
│ Detail Servis           │
│ Ganti oli                │
│ 7 Des 2026 · Rp 350.000  │
│ Keterangan ...           │
│ [foto] [foto]            │
│ Tagihan terkait          │
│ Periode 3 · Rp 250.000   │
│ [Edit]          [Hapus]  │
└──────────────────────────┘
```

**Anatomi**: AppBar `Detail Servis` → jenis, tanggal, biaya → keterangan → foto → Tagihan terkait → `Edit`/`Hapus`.

**Aksi**: `Edit`; `Hapus` (ConfirmDialog).

**Copy**: `Jenis`, `Tanggal`, `Biaya`, `Keterangan`, `Foto`, `Tagihan terkait`, `Edit`, `Hapus`; konfirmasi hapus `Servis <jenis> beserta Penyesuaian terkait akan dihapus. Status Tagihan dapat berubah. Tindakan ini tidak dapat dibatalkan.`

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView`. |
| Error | `ErrorRetry` + `Coba lagi`. |
| Tanpa foto/Tagihan | Section terkait disembunyikan. |
| Success | Detail tampil; SnackBar setelah edit/hapus. |

### 6.7 Pengaturan

Tujuan: mengelola Sewa, pengingat, dan data.

```
┌──────────────────────────┐
│ Pengaturan               │
│ ┌ Sewa ────────────────┐ │
│ │ Status     [Aktif]   │ │
│ │ Mulai 12 Nov 2026    │ │
│ │ Tarif Rp 600.000     │ │
│ │ [Edit Sewa]          │ │
│ │ [Ubah Tarif]         │ │
│ │ [Nonaktifkan Sewa]   │ │
│ └──────────────────────┘ │
│ ┌ Pengingat ───────────┐ │
│ │ [x] Aktifkan         │ │
│ │ Waktu 08:00      ▸   │ │
│ └──────────────────────┘ │
│ ┌ Data ────────────────┐ │
│ │ [Ekspor Backup]      │ │
│ │ [Impor Backup]       │ │
│ └──────────────────────┘ │
│ [Tentang]                │
│ Versi 1.0.0              │
└──────────────────────────┘
```

- **SCR-41** Sewa nonaktif: tampilkan status, tanggal berakhir, dan disable `Ubah Tarif` serta `Nonaktifkan Sewa`. Jangan tawarkan reaktivasi. Setelah nonaktif, hanya Pembayaran yang tetap bisa dibuat/diubah/dihapus; Penyesuaian dan Servis read-only.
- **SCR-42** `Ubah Tarif` memakai dialog tarif + tanggal berlaku; tanggal tidak boleh sebelum tanggal mulai. Tarif berlaku untuk semua Periode yang mulai pada atau setelah tanggal itu, termasuk yang sudah Lunas; preview menampilkan dampak per Periode dan konfirmasi menyebut Periode yang statusnya berubah.
- **SCR-43** `Nonaktifkan Sewa` memakai date picker + `ConfirmDialog`; date picker dibatasi `tanggal mulai ≤ berakhir ≤ hari ini` dan Periode yang sudah ada dipertahankan. Setelah sukses, Beranda berubah ke state nonaktif.
- **SCR-44** Pengingat: switch + `TimeField`; perubahan langsung disimpan tanpa dialog teks.
- **SCR-45** Izin notifikasi ditolak: tampilkan pesan inline dan jangan aktifkan switch. Bila penolakan permanen, tampilkan tombol `Buka pengaturan sistem`.
- **SCR-46** Ekspor Backup menghasilkan satu arsip zip berisi `backup.json` + file foto, memakai file picker save; Impor memakai picker file, validasi arsip, lalu `ImportBackupDialog` dengan ringkasan dan konfirmasi replace-all. Versi backup lebih baru dari aplikasi ditolak dengan pesan yang menyebut versinya; versi lama dimigrasikan.
- **SCR-47** Impor sukses me-refresh semua tab dan menampilkan SnackBar versi backup.
- **SCR-48** Semua aksi destruktif di Pengaturan memakai `ConfirmDialog`.
- **SCR-56** Baris `Tentang` membuka halaman versi dan lisensi (`showLicensePage`); tidak ada tautan jaringan.
- **SCR-58** Notifikasi pengingat: judul `Pengingat sewa`, body `Periode N jatuh tempo hari ini: Rp X`, tap membuka tab Tagihan dengan kartu Periode itu ter-expand. Pengingat dijadwalkan untuk Tagihan yang belum lunas dengan Jatuh Tempo pada hari ini atau sesudahnya, termasuk proyeksi satu periode berikutnya pada Sewa aktif; inexact alarm tetap dipakai.
- **SCR-64** `Edit Sewa` membuka dialog untuk identitas mobil, pemberi sewa, dan catatan; tanggal mulai dan tarif tidak diubah di sini.

**Anatomi**: AppBar `Pengaturan` → kartu `Sewa` → kartu `Pengingat` → kartu `Data` → `Tentang` → versi.

**Aksi**: `Edit Sewa`; `Ubah Tarif`; `Nonaktifkan Sewa`; toggle pengingat; ubah `Waktu`; `Ekspor Backup`; `Impor Backup`; `Tentang`.

**Copy**: `Sewa`; `Status`; `Aktif`/`Nonaktif`; `Mulai`; `Tarif`; `Edit Sewa`; `Ubah Tarif`; `Nonaktifkan Sewa`; `Pengingat`; `Aktifkan`; `Waktu`; `Data`; `Ekspor Backup`; `Impor Backup`; `Tentang`; `Versi`; SnackBar `Pengingat diperbarui.`, `Backup tersimpan.`, `Backup versi X dipulihkan.`

**State**:

| State | Tampilan |
|---|---|
| Loading | `LoadingView`. |
| Error | Pesan inline + `Coba lagi`. |
| Izin ditolak | Pesan inline; switch pengingat off + `Buka pengaturan sistem` bila permanen. |
| Success | SnackBar setelah simpan/ekspor/impor. |

### 6.8 Dialog & Sheet

- **SCR-49** `PenyesuaianDialog`: SegmentedButton `Potongan`/`Biaya tambahan`, `MoneyField`, alasan wajib, catatan opsional, tanggal, foto opsional (maks 3), `Batal`/`Simpan`. Potongan dibatasi ≤ total jatuh tempo Tagihan sehingga total minimal nol. Bila Tagihan sudah Lunas, konfirmasi menyebut status akan terbuka kembali.
- **SCR-50** `UbahTarifDialog`: tarif baru, tanggal berlaku, dan preview dampak per Periode termasuk status yang berubah, mis. `Periode 3 (21–27 Des) Lunas → Sebagian; Periode 4 menjadi Rp 700.000`.
- **SCR-51** `ConfirmDialog` selalu menyebut objek + nominal + konsekuensi.
- **SCR-52** `ImportBackupDialog` menampilkan versi, jumlah Kewajiban, Pembayaran, Penyesuaian, Bukti Foto, dan kalimat `Seluruh data saat ini akan diganti.`
- **SCR-53** Date/time picker memakai komponen Material dengan `helpText` berbahasa Indonesia.

**PenyesuaianDialog**

```
┌──────────────────────────┐
│ Penyesuaian              │
│ [Potongan][Biaya tambah] │
│ Nominal                  │
│ [ Rp 50.000           ]  │
│ Alasan *                 │
│ [                     ]  │
│ Catatan (opsional)       │
│ [                     ]  │
│ Tanggal  7 Des 2026  ▸   │
│ Foto bukti  [+ Tambah]   │
│ [Batal]        [Simpan]  │
└──────────────────────────┘
```

**Anatomi**: judul → SegmentedButton → `Nominal` → `Alasan` → `Catatan` → `Tanggal` → `Foto bukti` → `Batal`/`Simpan`.

**Aksi**: pilih tipe; isi field; tanggal; foto; simpan.

**Copy**: `Penyesuaian`; `Potongan`, `Biaya tambahan`; `Nominal`; `Alasan`; `Catatan (opsional)`; `Tanggal`; `Foto bukti (opsional)`; `Tambah foto`; `Batal`, `Simpan`; error `Alasan wajib diisi.`, `Nominal harus lebih dari 0.`, `Potongan melebihi total Tagihan.`

**State**: default; validasi inline; konfirmasi bila Tagihan Lunas; menyimpan; sukses = dialog tertutup + SnackBar `Penyesuaian tersimpan.`

**UbahTarifDialog**

```
┌──────────────────────────┐
│ Ubah Tarif               │
│ Tarif baru               │
│ [ Rp 700.000          ]  │
│ Tanggal berlaku          │
│ 1 Jan 2027          ▸    │
│ Periode 3 tetap Rp 600.000
│ Periode 4 menjadi Rp 700.000
│ [Batal]        [Simpan]  │
└──────────────────────────┘
```

**Anatomi**: judul → `Tarif baru` → `Tanggal berlaku` → preview per Periode → `Batal`/`Simpan`.

**Aksi**: isi tarif; pilih tanggal; simpan.

**Copy**: `Ubah Tarif`; `Tarif baru`; `Tanggal berlaku`; `Batal`, `Simpan`; error `Tarif harus lebih dari 0.`, `Tanggal tidak boleh sebelum tanggal mulai.`

**State**: default; preview diperbarui saat input berubah; validasi; konfirmasi bila status Periode berubah; menyimpan.

**ConfirmDialog**

```
┌──────────────────────────┐
│ Hapus Pembayaran?        │
│ Pembayaran 7 Des 2026    │
│ sebesar Rp 600.000 ...   │
│ [Batal]        [Hapus]   │
└──────────────────────────┘
```

**Anatomi**: judul pertanyaan → konsekuensi → `Batal` → aksi konfirmasi di kanan.

**Aksi**: `Batal`; aksi destruktif (warna `error`).

**Copy**: mengikuti `CPY-20`; contoh `Hapus Pembayaran?` / `Pembayaran 7 Des 2026 sebesar Rp 600.000 beserta rinciannya akan dihapus. Tindakan ini tidak dapat dibatalkan.` / `Batal`, `Hapus`; `Nonaktifkan Sewa?` / `Sewa akan berakhir pada 10 Jan 2027. Setelah itu data hanya bisa dilihat dan Tagihan yang tersisa tetap bisa dibayar.` / `Batal`, `Nonaktifkan`.

**State**: default; aksi disabled selama proses.

**ImportBackupDialog**

```
┌──────────────────────────┐
│ Impor Backup            │
│ Versi 1                  │
│ Tagihan 12 · Pembayaran 8│
│ Penyesuaian 3 · Foto 5   │
│ Seluruh data saat ini    │
│ akan diganti.            │
│ [Batal]        [Impor]   │
└──────────────────────────┘
```

**Anatomi**: judul → ringkasan versi dan jumlah → peringatan → `Batal`/`Impor`.

**Aksi**: `Batal`; `Impor`.

**Copy**: `Impor Backup`; `Versi`; `Tagihan`; `Pembayaran`; `Penyesuaian`; `Foto bukti`; `Seluruh data saat ini akan diganti.`; `Batal`, `Impor`.

**State**: default; versi lebih baru = error inline `Backup versi X lebih baru dari aplikasi.`; importing; sukses = SnackBar `Backup versi X dipulihkan.`

**EditSewaDialog**

```
┌──────────────────────────┐
│ Edit Sewa                │
│ Identitas mobil          │
│ [ B 1234 XYZ          ]  │
│ Pemberi sewa             │
│ [ Nama                ]  │
│ Catatan                  │
│ [                     ]  │
│ [Batal]        [Simpan]  │
└──────────────────────────┘
```

**Anatomi**: judul → `Identitas mobil` → `Pemberi sewa` → `Catatan` → `Batal`/`Simpan`.

**Aksi**: isi field; simpan.

**Copy**: `Edit Sewa`; `Identitas mobil`; `Pemberi sewa`; `Catatan`; `Batal`, `Simpan`.

**State**: default; menyimpan; sukses = dialog tertutup + SnackBar `Sewa diperbarui.`

### 6.9 Tabel State

| Layar | Loading | Empty | Error | Success |
|---|---|---|---|---|
| Onboarding | — | — | inline per langkah | Beranda + SnackBar |
| Beranda | `LoadingView` | `EmptyState` setup | `ErrorRetry` | SnackBar setelah aksi |
| Tagihan | `LoadingView` | `EmptyState` + CTA / reset filter | `ErrorRetry` | SnackBar |
| Pembayaran | `LoadingView` | `EmptyState` + CTA | `ErrorRetry` | SnackBar |
| Catat/Edit Pembayaran | `LoadingView` Tagihan | pesan tanpa Tagihan terbuka | `ErrorRetry` / inline | pop + SnackBar |
| Servis | `LoadingView` | `EmptyState` + CTA | `ErrorRetry` | SnackBar |
| Pengaturan | `LoadingView` | — | inline error + `Coba lagi` | SnackBar |

- **SCR-54** Tidak boleh ada layar kosong tanpa penjelasan. Empty state selalu menjelaskan kenapa kosong dan apa langkah berikutnya.
- **SCR-55** Error yang bisa di-retry wajib punya tombol `Coba lagi`. Error validasi form tidak memakai `ErrorRetry`.
- **SCR-62** `EmptyState` hanya untuk layar daftar/beranda; form yang tidak punya data memakai pesan inline, bukan `EmptyState`.
- **SCR-63** Bila belum ada Sewa, tab Tagihan, Pembayaran, dan Servis menampilkan `EmptyState` `Belum ada Sewa` dengan CTA `Buat Sewa`.
- **SCR-67** Urutan daftar: Kewajiban menaik nomor Periode; Pembayaran dan Servis terbaru di atas.

---

## 7. Format & Copy

### 7.1 Uang

- **CPY-01** Format: `Rp 600.000` — spasi setelah `Rp`, titik ribuan, tanpa desimal.
- **CPY-02** Negatif: `-Rp 10.000`.
- **CPY-03** Jangan pernah menampilkan integer mentah dari model. Selalu lewat `formatRupiah`.
- **CPY-04** Jangan menyingkat nominal (`600rb`, `1,2jt`) kecuali ruang sempit yang dijelaskan di aturan layar.
- **CPY-05** Nominal penting memakai tabular figures dan rata kanan pada kolom.

### 7.2 Tanggal & Waktu

- **CPY-06** Tanggal: `7 Des 2026`.
- **CPY-07** Rentang: `7–13 Des 2026`; bila beda bulan: `28 Des 2026 – 3 Jan 2027`.
- **CPY-08** Jangan menampilkan tanggal relatif saja (`kemarin`, `besok`). Relatif boleh sebagai tambahan, absolut wajib.
- **CPY-09** Jam: `HH:mm` 24 jam, contoh `08:00`.

### 7.3 Status & Label

- **CPY-10** Status Tagihan hanya: `Belum Bayar`, `Sebagian`, `Lunas`.
- **CPY-11** Istilah terlarang di UI: `invoice`, `transaksi`, `cicilan`, `error` sebagai teks mentah, dan `Terjadi kesalahan` tanpa tindakan.
- **CPY-12** Status Sewa: `Aktif`, `Nonaktif`.
- **CPY-13** Tipe Penyesuaian di UI: `Potongan`, `Biaya tambahan`.

### 7.4 Alias UI ↔ Domain

Domain tetap memakai istilah `GLOSSARY.md`. UI memakai padanan sehari-hari ini.

| Domain | Label UI |
|---|---|
| Perjanjian Sewa | Sewa |
| Periode Sewa | Periode |
| Kewajiban | Tagihan |
| Pembayaran | Pembayaran |
| Alokasi | Rincian |
| Penyesuaian | Penyesuaian |
| Tunggakan | Tunggakan |
| Bukti Foto | Foto Bukti |
| Catatan Servis | Servis |

- **CPY-14** Alias UI tidak boleh dipakai sebagai nama class, field, atau method domain.
- **CPY-15** `Kewajiban` tetap dipakai di kode dan `GLOSSARY.md`; `Tagihan` hanya label UI.

### 7.5 Tone & Aturan Copy

- **CPY-16** Tone: tenang, ringkas, manusiawi. Sentence case. Tanpa tanda seru dan emoji.
- **CPY-17** Tombol memakai kata kerja: `Simpan Pembayaran`, `Catat Servis`, `Nonaktifkan Sewa`. Bukan `OK` atau `Submit`.
- **CPY-18** Empty state: judul + alasan + CTA.
- **CPY-19** Error: apa yang terjadi + apa yang bisa dilakukan. Contoh: `Nominal harus lebih dari 0.` bukan `Invalid input`.
- **CPY-20** Konfirmasi destruktif: objek + nominal + konsekuensi. Contoh: `Pembayaran 7 Des 2026 sebesar Rp 600.000 beserta rinciannya akan dihapus. Tindakan ini tidak dapat dibatalkan.`
- **CPY-21** Jangan menyalahkan pengguna. Hindari `Kamu salah input`.
- **CPY-22** Jangan memakai istilah teknis internal (`repository`, `JSON`, `null`) di pesan pengguna.

---

## 8. Aksesibilitas

- **A11Y-01** Target sentuh minimal `48×48`.
- **A11Y-02** `StatusChip` wajib `Semantics(label: 'Status: <label>')`.
- **A11Y-03** Teks status tidak boleh hilang saat warna dimatikan atau mode kontras tinggi.
- **A11Y-04** Ikon dekoratif wajib `ExcludeSemantics`; ikon aksi wajib label.
- **A11Y-05** Kontras teks minimal `4.5:1`; teks besar minimal `3:1`.
- **A11Y-06** Dukung text scaling minimal 200% tanpa overflow. Hindari tinggi tetap untuk teks.
- **A11Y-07** Urutan fokus mengikuti urutan visual.
- **A11Y-08** Dialog memerangkap fokus dan mengembalikannya ke pemicu.
- **A11Y-09** Error form diumumkan pembaca layar saat muncul.
- **A11Y-10** Hormati reduce motion (`MOT-04`).
- **A11Y-11** Jangan memakai `labelSmall` untuk informasi kritis; label hanya untuk caption/status pendek.
- **A11Y-12** Nominal penting punya label yang terbaca jelas, bukan hanya simbol.
- **A11Y-13** Baris yang bisa di-expand memakai `Semantics(button: true, expanded: <bool>, label: 'Detail Periode N')`.
- **A11Y-14** Progress diumumkan sebagai `<persen>% terbayar dari <nominal>`.
- **A11Y-15** Tombol tambah foto berlabel `Tambah foto`; tiap thumbnail punya tombol hapus berlabel `Hapus foto N`.

---

## 9. Checklist Verifikasi

Centang di setiap PR UI.

| # | Cek | Aturan | Cara | Status |
|---|---|---|---|---|
| 1 | Tidak ada warna hardcoded di `lib/ui` | COL-01 | `Script` (`sh scripts/check_ui_tokens.sh`) | [x] |
| 2 | Hanya 4 role teks dan 2 weight | TYP-01, TYP-02 | `Script` | [x] |
| 3 | Tidak ada `fontSize`, `fontFamily`, radius, spacing manual | TYP-04, TYP-06, VIS-01, SPC-01 | `Script` | [x] |
| 4 | Semua uang memakai `formatRupiah` + tabular figures | TYP-03, CPY-01, CPY-05 | `Review` | [x] |
| 5 | Status selalu teks + warna | PRN-03, COL-03, CMP-07 | `Review` | [x] |
| 6 | Kontras light & dark lolos | A11Y-05, COL-06 | `Review` | [x] |
| 7 | Target sentuh ≥ 48 | SPC-04, A11Y-01 | `Review` | [x] |
| 8 | Text scale 200% tanpa overflow | A11Y-06 | `Review` | [x] |
| 9 | Setiap layar punya loading/empty/error/success | SCR-54, SCR-55 | `Review` | [x] |
| 10 | Empty state punya CTA kontekstual | CMP-03, CPY-18 | `Review` | [x] |
| 11 | Aksi destruktif punya konfirmasi | PRN-04, CMP-02, CPY-20 | `Review` | [x] |
| 12 | Tidak ada istilah terlarang | CPY-11 | `Script` | [x] |
| 13 | Alias UI tidak bocor ke domain | DOC-06, CPY-14 | `Review` | [x] |
| 14 | Tidak ada kartu bertingkat | SPC-06, CMP-08 | `Review` | [x] |
| 15 | Tidak ada gradien/glassmorphism | VIS-03 | `Review` | [x] |
| 16 | Motion menghormati reduce motion | MOT-04, A11Y-10 | `Review` | [x] |
| 17 | Ikon adaptive + monochrome valid | AST-01–AST-05 | `Review` | [x] |
| 18 | Tidak ada logo Flutter | AST-03 | `Review` | [x] |
| 19 | `sh scripts/check.sh` hijau | DOC-05 | `Script` | [x] |

`Script` dijalankan otomatis di CI/`check.sh`; `Review` dikerjakan manual di PR. Kolom `Status` mencatat hasil sapuan terakhir dan di-reset saat PR UI berikutnya.

---

## 10. Non-goals

- Layout web dan desktop.
- Layout tablet khusus; konten tetap dibatasi `600`.
- Theming atau palet yang bisa dikustomisasi pengguna.
- Lokalisasi ke bahasa selain Indonesia.
- Multi-Perjanjian Sewa; satu per data sesuai `docs/adr/0001-satu-perjanjian-sewa-per-data.md`.
- Animasi eksperimental, parallax, atau animasi dekoratif.
- Set ikon custom di luar Material Symbols Rounded.
- Ikon launcher iOS, web, atau desktop.
- Ilustrasi foto, 3D, atau stok.
- Gamifikasi, sosial, atau cloud sync.
- Penggantian domain model di luar kebutuhan desain ini.
