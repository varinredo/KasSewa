# Satu Perjanjian Sewa per data

Aplikasi mencatat satu **Perjanjian Sewa** pribadi per pengguna, dan repository menyimpan satu `perjanjianAktif`. Kami memutuskan tetap memakai model satu perjanjian seumur data: siklus hidup diakhiri dengan status **Perjanjian Sewa Nonaktif**, bukan dengan membuat perjanjian baru. Ini menjaga riwayat **Kewajiban** dan **Pembayaran** tetap utuh tanpa migrasi ke model daftar.

**Considered Options**: model daftar multi-perjanjian (ditunda sampai ada kebutuhan nyata), dan menimpa perjanjian lama saat membuat baru (ditolak karena menghapus riwayat).

**Consequences**: UI wajib menampilkan state **Perjanjian Sewa Nonaktif** dan tidak menawarkan pembuatan perjanjian baru setelah nonaktif. Dukungan multi-perjanjian memerlukan migrasi data dan perubahan canonical API.
