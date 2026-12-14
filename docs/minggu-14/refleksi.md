# Refleksi Minggu 14

**1. Bug paling mengejutkan.**
BUG-01: halaman sudah menampilkan pesan galat dengan rapi, tetapi tidak
memberi jalan keluar. Waktu jaringan pulih, pesan tetap ada sampai halaman
di-refresh. Perbaikannya bukan sekadar menambah tombol — `StreamBuilder`
harus benar-benar berlangganan ulang. Itu sebabnya tombol **Coba Lagi**
dipasangkan dengan `ValueKey(_percobaan)` dan `streamFactory`, lalu dikunci
dengan uji deterministik di `test/widget_test.dart`.

**2. Mengapa ekspektasi harus ditulis sebelum tombol ditekan.**
Tanpa ekspektasi terukur, "berhasil" bisa berarti dua hal berbeda. Di TC-05
misalnya, ekspektasinya bukan "pesanan gagal" melainkan "pesan menyebut stok
tersisa dan tidak ada dokumen baru". Ini yang membuat uji bisa diulang orang
lain dan diverifikasi dari Firestore.

**3. Yang dituntaskan sebelum deploy Minggu 15.**
Seluruh bug P0/P1 di `bug-log.md` ditutup dan regresinya dikunci dengan test.
Khususnya alur offline → pulih, karena aplikasi akan didemokan lewat URL publik
dari perangkat yang belum tentu memiliki koneksi stabil.
