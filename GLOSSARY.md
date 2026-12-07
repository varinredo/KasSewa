# KasSewa

Konteks pencatatan kewajiban dan pembayaran sewa mobil pribadi untuk kerja.

## Bahasa

**Perjanjian Sewa**:
Kesepakatan sewa 1 mobil antara pemilik aplikasi dan pemberi sewa, dengan tanggal mulai dan tarif rujukan per **Periode Sewa**.
_Hindari_: Kontrak (ambigu dengan dokumen hukum), rental (generik)
_UI_: Sewa

**Perjanjian Sewa Nonaktif**:
**Perjanjian Sewa** yang sudah berakhir pada tanggal tertentu; tidak menghasilkan **Periode Sewa** baru, tetapi seluruh riwayat **Kewajiban** dan **Pembayaran** tetap dapat dilihat.
_Hindari_: Perjanjian selesai, perjanjian berakhir (sebagai nama status)
_UI_: Sewa Nonaktif

**Periode Sewa**:
Satuan waktu sewa sepanjang 7 hari berturut-turut yang dihitung sejak tanggal mulai **Perjanjian Sewa**; menjadi unit kewajiban pembayaran.
_Hindari_: Minggu kalender, bulan
_UI_: Periode

**Kewajiban**:
Tagihan untuk 1 **Periode Sewa** pada **Perjanjian Sewa**, dengan nominal yang harus dipenuhi dan status pemenuhan.
_Hindari_: Invoice
_UI_: Tagihan

**Jatuh Tempo**:
Hari terakhir **Periode Sewa** tempat **Kewajiban** berada; setelah tanggal itu lewat, sisa **Kewajiban** yang belum lunas menjadi **Tunggakan**.
_Hindari_: Due date, deadline
_UI_: Jatuh tempo

**Pembayaran**:
Catatan uang yang benar-benar dibayarkan pemilik aplikasi pada tanggal tertentu untuk memenuhi satu atau lebih **Kewajiban**.
_Hindari_: Transaksi (terlalu generik), cicilan (mengunci makna)

**Bukti Foto**:
Foto yang dilampirkan pada **Pembayaran**, **Penyesuaian**, atau **Catatan Servis** sebagai bukti pencatatan.
_Hindari_: Struk, receipt (belum tentu ada)
_UI_: Foto Bukti

**Alokasi**:
Pembagian nominal satu **Pembayaran** ke satu atau lebih **Kewajiban**.
_Hindari_: Split payment (istilah teknis)
_UI_: Rincian

**Tunggakan**:
Sisa nominal **Kewajiban** yang sudah jatuh tempo tetapi belum lunas.
_Hindari_: Utang (terlalu umum)

**Penyesuaian**:
Perubahan nominal pada **Kewajiban** (potongan atau biaya tambahan) beserta alasannya, yang memengaruhi total tagihan periode. Bila berasal dari **Catatan Servis**, penyesuaian tetap terikat pada catatan itu.
_Hindari_: Diskon (hanya satu arah), koreksi (terlalu generik)

**Catatan Servis**:
Satu kejadian perawatan mobil (perbaikan, servis rutin, ganti suku cadang) yang dicatat pemilik aplikasi, dengan biaya dan bukti opsional; dapat dikaitkan ke **Kewajiban** melalui **Penyesuaian**.
_Hindari_: Perbaikan, maintenance
_UI_: Servis
