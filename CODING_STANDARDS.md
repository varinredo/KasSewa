# Coding Standards

Aturan di sini untuk judgement call yang tidak tertangkap analyzer/formatter/test.

- **Kosakata domain:** string UI, nama tipe, dan nama test pakai istilah `GLOSSARY.md`. Jangan pakai sinonim yang ditandai "Hindari" di glossary (contoh: "mingguan/minggu kalender" untuk Periode Sewa). Pengecualian: alias UI resmi di `DESIGN.md` §7.4 (`Tagihan`, `Rincian`, `Servis`, dst.) boleh dipakai di string UI; kode domain tetap memakai istilah kanonik.
- **Seam domain:** logika bisnis di `lib/domain/` tetap pure Dart; akses waktu lewat `Clock`, akses data lewat `KasSewaRepository`. UI/platform sebagai adapter tipis.
- **Import Material:** UI memakai `package:material_ui/material_ui.dart`; `package:flutter/material.dart` ditolak oleh `scripts/check_ui_imports.sh`.
- **Navigasi service:** `lib/domain/services/kassewa_service.dart` dibagi dengan marker `// ---------- ... ----------`; cari marker sebelum edit. Seksi: Perjanjian Sewa lifecycle, Perubahan tarif, Pembayaran, Penyesuaian, Kewajiban.
- **Menambah model domain:** sentuh berurutan `lib/domain/models/<model>.dart`, `lib/domain/repositories/kassewa_repository.dart`, `lib/data/repositories/file_kassewa_repository.dart`, `test/helpers/fakes.dart`, `docs/canonical-api.md`, lalu tes domain/integrasi. Jangan lupa mapping JSON di file repo dan fakes. Kecuali model non-persisten yang hanya state domain/UI (mis. `DashboardNonaktif`): cukup `lib/domain/models/` + `docs/canonical-api.md` + tes, tanpa repository/file repo/fakes/JSON.
- **Repository aktif:** `ambilPerjanjianAktif` mengembalikan perjanjian tersimpan (aktif maupun nonaktif) agar riwayat tetap dapat diakses; status aktif/nonaktif ditentukan oleh field `aktif`.

- **Tanpa alias spekulatif:** Jangan menambah method/parameter/field alias untuk menebak nama API atau bentuk data. Gunakan kosakata kanonik `GLOSSARY.md` (satu nama per konsep). Jika butuh kompatibilitas, buktikan kebutuhan dari spec/test, bukan spekulasi. Setiap issue wajib menuliskan "Canonical API" (model/repository/service) sebelum implementasi; alias hanya boleh jika canonical API issue tersebut memang memuatnya. Contoh pelanggaran: menambah `catatPenyesuaian`/`buatPenyesuaian` sebagai alias `tambahPenyesuaian`, atau param `reason` sebagai alias `alasan`. Larangan ini juga mencakup alias `typedef` untuk seam/domain (mis. `typedef NotifikasiScheduler = PengingatScheduler`) kecuali tercantum di Canonical API.
- **Tes perilaku baru wajib:** Setiap issue yang menambah perilaku domain wajib menyertakan tes domain yang mencakup perilaku tersebut sebelum commit.
- **Daftar kanonik (ringkas):** lihat `docs/canonical-api.md`. Alias query/service yang tidak tercantum (mis. `buatPembayaran`, `ubahPembayaran`, `ambilDaftarKewajiban`) dilarang.
- **Satu sumber kebenaran nama:** Jika nama di daftar terlarang `scripts/check_no_speculative_aliases.sh` menjadi kanonik, hapus dari daftar itu dan tambahkan ke `docs/canonical-api.md` dalam commit yang sama. Jangan biarkan satu nama ada di dua daftar sekaligus.
- **Form sinkronisasi:** Dalam form, pilih satu sumber kebenaran—baik `onSaved` via `FormState.save()`, atau baca controller di submit—jangan keduanya.
- **TDD form:** Untuk layar form, tulis widget test (validasi + alur simpan) sebelum implementasi bila memungkinkan.

## UI feedback (review)
- State loading/empty/error mengikuti `DESIGN.md` §6 (SCR-54, SCR-55): error memakai `ErrorRetry` dengan pesan ramah; detail teknis hanya debug.
- SnackBar sukses: ikon centang + durasi `AppMotion.snackBar` (3 detik) sesuai `DESIGN.md` MOT-05 dan CMP-13. Contoh: `SnackBar(content: Row(children: [Icon(Icons.check_circle_outline), SizedBox(width: AppSpacing.sm), Text('...')]), duration: AppMotion.snackBar)`.
- Ikon dekoratif di SnackBar, `EmptyState`, `ErrorRetry`, dan `LoadingView` memakai `ExcludeSemantics` (lihat `DESIGN.md` A11Y-04).
- Kontrol interaktif kustom (mis. `InkWell`) wajib punya target sentuh minimal 48×48 via `ConstrainedBox(minHeight: 48)` atau setara.
- FAB yang labelnya berpotensi duplikat dengan CTA empty-state gunakan icon-only + tooltip.
