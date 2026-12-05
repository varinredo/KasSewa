# Coding Standards

Aturan di sini untuk judgement call yang tidak tertangkap analyzer/formatter/test.

- **Kosakata domain:** string UI, nama tipe, dan nama test pakai istilah `GLOSSARY.md`. Jangan pakai sinonim yang ditandai "Hindari" di glossary (contoh: "mingguan/minggu kalender" untuk Periode Sewa).
- **Seam domain:** logika bisnis di `lib/domain/` tetap pure Dart; akses waktu lewat `Clock`, akses data lewat `KasSewaRepository`. UI/platform sebagai adapter tipis.

- **Tanpa alias spekulatif:** Jangan menambah method/parameter/field alias untuk menebak nama API atau bentuk data. Gunakan kosakata kanonik `GLOSSARY.md` (satu nama per konsep). Jika butuh kompatibilitas, buktikan kebutuhan dari spec/test, bukan spekulasi. Setiap issue wajib menuliskan "Canonical API" (model/repository/service) sebelum implementasi; alias hanya boleh jika canonical API issue tersebut memang memuatnya. Contoh pelanggaran: menambah `catatPenyesuaian`/`buatPenyesuaian` sebagai alias `tambahPenyesuaian`, atau param `reason` sebagai alias `alasan`.
- **Daftar kanonik (ringkas):** lihat `docs/canonical-api.md`. Alias query/service yang tidak tercantum (mis. `buatPembayaran`, `ubahPembayaran`, `ambilDaftarKewajiban`) dilarang.
