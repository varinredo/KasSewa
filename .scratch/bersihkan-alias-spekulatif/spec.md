# Bersihkan alias spekulatif di domain KasSewa

Status: ready-for-agent

## Problem Statement

Domain KasSewa (`Pembayaran`, `Alokasi`, dan `KasSewaService`) memuat banyak alias method, parameter, dan getter yang tidak tercantum dalam Canonical API issue manapun. Alias ini ditambahkan secara spekulatif untuk "menebak" nama API yang mungkin dipakai, sehingga melanggar `CODING_STANDARDS.md` ("Tanpa alias spekulatif"). Akibatnya modul domain membengkak, reviewer sulit membedakan API kanonik dari alias, dan pemeliharaan menjadi lebih berat tanpa manfaat nyata. Tidak ada pemanggil eksternal yang menggunakan alias tersebut.

## Solution

Hapus semua alias spekulatif dari domain model dan service, sehingga hanya API kanonik yang tersisa. Tidak ada perubahan perilaku: pemanggil yang sudah menggunakan nama kanonik tidak terpengaruh. Semua tes domain tetap lulus dan analyzer tetap bersih.

## User Stories

1. As a pengembang, I want the domain module to expose only the canonical API, so that there is one name per concept and the codebase stays small.
2. As a pengembang, I want speculative aliases removed, so that reviewers do not have to distinguish real API from guesses.
3. As a pengembang, I want `Pembayaran` and `Alokasi` to accept only their canonical constructor parameters, so that model construction is unambiguous.
4. As a pengembang, I want `KasSewaService` to expose only canonical method names, so that callers have a single entry point per action.
5. As a pengembang, I want canonical parameter names to be the only accepted ones, so that tests and UI use consistent vocabulary.
6. As a pengembang, I want existing canonical callers and tests to keep working unchanged, so that cleanup does not break behavior.
7. As a pengembang, I want the file size of `kassewa_service.dart` to shrink materially, so that the service is easier to read and review.
8. As a pengembang, I want analyzer and the full test suite to stay green throughout cleanup, so that regressions are caught immediately.

## Implementation Decisions

- Scope: modul domain `Pembayaran`, `Alokasi`, dan `KasSewaService`. Tidak menyentuh repository, UI, atau test kecuali penyesuaian pemanggilan jika ada (diprediksi tidak ada).
- Canonical model API: `Pembayaran` menerima `tanggalBayar`, `nominal`, `catatan`, `buktiFoto`, `alokasi`; `Alokasi` menerima `nominal`. Parameter dan getter alias (`tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `jumlahAlokasi`) dihapus.
- Canonical service API: `catatPembayaran`, `editPembayaran`, `hapusPembayaran`, `alokasikanSisa`, `simpanPembayaran` (upsert), `ambilKewajiban`/alias kanonik yang sudah ada di Canonical API issue sebelumnya, `ambilRiwayatPembayaran`/`ambilPembayaran`, dan method perjanjian. Alias method (`buatPembayaran`, `simpanPembayaranService`, `tambahPembayaran`, `rekamPembayaran`, `ubahPembayaran`, `perbaruiPembayaran`, `updatePembayaran`, `deletePembayaran`, `removePembayaran`, `lengkapiAlokasi`, `alokasiSisa`, `alokasikanSisaPembayaran`, `lengkapiAlokasiSisa`, dan alias query yang tidak ada di Canonical API) dihapus.
- Parameter alias pada service (`tanggal`, `tanggalPembayaran`, `jumlah`, `nominalBayar`, `nominalPembayaran`, `jumlahBayar`, `alokasis`, `daftarAlokasi`, `allocations`, `daftarAlokasis`) dihapus; hanya `tanggalBayar`, `nominal`, `alokasi`, `catatan`, `buktiFoto` yang tersisa.
- Pendekatan wide refactor: hapus alias per lapisan (model dulu, lalu method, lalu parameter) agar setiap langkah tetap bisa dikompilasi dan diuji.
- Repository alias `deletePembayaran`/`removePembayaran` di `KasSewaRepository` juga dihapus karena bukan Canonical API.

## Testing Decisions

- Tidak menambah tes perilaku baru; yang ada tetap menjadi regression guard.
- Tes domain yang sudah ada menggunakan nama kanonik, sehingga pembersihan alias tidak boleh memerlukan perubahan tes. Jika ada tes yang ternyata memakai alias, perbarui ke nama kanonik (itu sendiri membuktikan alias tidak diperlukan).
- Kriteria selesai: `flutter analyze` bersih dan `flutter test` lulus penuh.

## Out of Scope

- Perubahan perilaku bisnis apa pun.
- Refactor struktur internal (mis. memecah `kassewa_service.dart`) di luar penghapusan alias.
- Penanganan alias di UI/platform (tidak ada yang memakai alias saat ini).
- Penambahan fitur baru.

## Further Notes

- Sebelum menghapus, verifikasi pemakaian alias di seluruh repo (lib, test, ui). Saat ini tidak ada pemanggil eksternal, sehingga penghapusan aman.
- Jika ditemukan pemanggil tersembunyi, hentikan dan perbarui pemanggil ke nama kanonik terlebih dahulu.
