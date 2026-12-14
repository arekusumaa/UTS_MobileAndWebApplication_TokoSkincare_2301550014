# Bug Log — Minggu 14

Prioritas: **P0** = kritis (menghalangi demo/rilis), **P1** = tinggi (alur utama
terganggu), **P2** = sedang (gangguan kecil / kosmetik).

| ID | Prioritas | Berkas | Gejala & langkah repro | Dampak | Perbaikan | Status |
|---|---|---|---|---|---|---|
| BUG-01 | **P0** | `lib/widgets/common/stream_keadaan.dart` | Matikan jaringan lalu buka Beranda/Riwayat. `snapshot.hasError` menampilkan teks galat tetapi **tidak ada tombol pemulihan**; pengguna harus reload manual | Layar "mati" saat koneksi pulih, demo bisa gagal | `StreamKeadaan` jadi `StatefulWidget`; `EmptyState` diberi tombol **Coba Lagi**; `ValueKey(_percobaan)` + `streamFactory` membuka ulang langganan | ✅ Fixed |
| BUG-02 | **P1** | `lib/services/layanan_firestore.dart` | `simulasiError` bertipe `final`, sehingga uji tidak bisa menyimulasikan transisi offline → online | Tidak ada regresi otomatis untuk tombol Coba Lagi | Field diubah jadi mutable; ditambah `aturSimulasiGagal({gagalMuat, gagalTulis})` dan `simulasiGagalTulis` | ✅ Fixed |
| BUG-03 | **P1** | `lib/screens/customer/daftar_produk_screen.dart` | Cari kata kunci yang tidak cocok → EmptyState hanya berkata "Coba ubah kata kunci", tanpa aksi | Pengguna baru bingung harus mengubah filter manual | Tombol **Reset Filter** memanggil `clearFilters()` dan mengosongkan controller | ✅ Fixed |
| BUG-04 | **P2** | `lib/screens/admin/kelola_produk_screen.dart` | Buka Kelola Produk → subtitle menampilkan `[Instance of Product]` | Teks tidak profesional | Interpolasi diperbaiki menjadi `'${products.length} produk'` | ✅ Fixed |
| BUG-05 | **P1** | `lib/providers/auth_provider.dart`, `lib/data/data_sources/mock_user_source.dart` | Login `admin@skincare.id` → badge sempat "Pelanggan" sebelum profil Firestore termuat; mode mock tidak mencocokkan UID | Admin sempat melihat tampilan pelanggan | `tentukanRole()` memakai profil Firestore + fallback email; `MockUserSource(emailSaatIni: ...)` | ✅ Fixed |
| BUG-06 | **P2** | `scripts/serve_web_no_cache.py` | Setelah `flutter build web --release`, tab lama tetap menampilkan UI lama | Dosen bisa melihat tampilan kedaluarsa saat demo | Server lokal dengan header `no-store, no-cache, must-revalidate`; README menganjurkan Ctrl+Shift+R | ✅ Fixed |

## Sisa bug

Tidak ada bug **P0/P1** yang tersisa. Dua catatan produksi (bukan bug fungsi
demo) sudah didokumentasikan di `docs/minggu-10/keputusan-keamanan.md`:
pengurangan stok masih sisi klien karena paket Spark tanpa Cloud Functions, dan
gambar produk masih placeholder gradien.
