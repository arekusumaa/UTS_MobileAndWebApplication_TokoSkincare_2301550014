# Tabel Uji — Minggu 14 (Pengujian & Bug Log)

Proyek: **SkinCare Store** · NIM 23.01.55.0014 · Kelas A1/A2DLC

Delapan test case ini melampaui minimal lima kasus dan **menyelimut keempat
kondisi wajib**: input benar, input salah, data kosong, dan koneksi gagal.
Kolom "Hasil" diisi dari hasil eksekusi nyata, bukan asumsi.

| ID | Kondisi | Skenario uji | Ekspektasi terukur | Cara uji | Hasil |
|---|---|---|---|---|---|
| TC-01 | Input benar | Login `rina@mail.com` / `123456` | Masuk `/beranda`, nama "Rina" tampil di sapaan | Chrome + `uji-login-m9.js` | SESUI |
| TC-02 | Input salah | Login password salah | Tetap di `/login`, banner "Email atau password salah" | Chrome + `uji-login-m9.js` | SESUI |
| TC-03 | Input salah | Checkout dikirim dengan nama/telepon/alamat kosong | Kirim ditolak; pesan merah muncul di kolom wajib; tidak ada dokumen `orders` baru | `flutter test` + validator | SESUI |
| TC-04 | Input benar | Tambah → ubah harga → batal hapus → hapus produk admin | Batal mempertahankan dokumen; Hapus menghapus dan SnackBar tampil; `products` kembali 10 | `uji-crud-produk.js` 5/5 | SESUI |
| TC-05 | Input salah | Checkout stok kurang / pesanan identik masih Menunggu | Pesanan ditolak, pesan menyebut stok tersisa atau duplikat; tidak ada tulisan Firestore | `layanan_toko_test.dart` + `uji-modul-m10.js` | SESUI |
| TC-06 | Data kosong | Akun baru tanpa pesanan; pencarian produk tak cocok | "Belum ada pesanan" vs "Produk tidak ditemukan"; tombol **Reset Filter** mengembalikan 10 produk | `widget_test.dart` + Chrome | SESUI |
| TC-07 | Koneksi gagal | Stream Firestore error (simulasi `hasError`) | `EmptyState` ber-ikon `cloud_off` + tombol **Coba Lagi**; tidak crash | `widget_test.dart` (deterministik) | SESUI |
| TC-08 | Koneksi gagal | Tulis gagal saat Kirim/Simpan Profil, lalu jaringan pulih | Loading berhenti, SnackBar galat muncul; setelah pulih, `aturSimulasiGagal` + Coba Lagi memulihkan data | `widget_test.dart` (deterministik) | SESUI |

## Ringkasan eksekusi

| Perintah | Hasil |
|---|---|
| `flutter analyze` | 0 error, 0 warning |
| `flutter test --no-pub` | **70/70 lulus** (6 berkas test) |
| `node video/scripts/uji-crud-produk.js` | 5/5 SESUI, 0 console error |
| `node video/scripts/uji-fitur-lengkap.js` | 5/5 SESUI, 0 console error |
| `python scripts/uji_rules.py` | lihat `docs/minggu-10/hasil-uji-rules.json` |

> `flutter test` di lingkungan ini memerlukan
> `NO_PROXY=localhost,127.0.0.1,::1` agar emulator/VM tidak melalui proxy.

## Bukti offline

Simulasi offline deterministik ada di `test/widget_test.dart` grup
**Ketahanan offline & pemulihan (Minggu 14)**. Alur yang diuji:

1. `LayananMemori(simulasiError: true)` → stream melempar error.
2. UI menampilkan pesan ramah dan tombol **Coba Lagi**.
3. `layanan.aturSimulasiGagal(gagalMuat: false)` → koneksi pulih.
4. Tombol ditekan; `ValueKey(_percobaan)` memaksa langganan baru dibuka.
5. Data tampil kembali tanpa reload halaman.

Bukti browser (URL publik, request Firestore diblokir):
`bukti/28-offline-tanpa-firestore.png` dan `bukti/29-offline-pulih.png`, serta
`bukti/hasil-uji-offline.json`.

> Catatan jujur: SDK Firestore Web tidak selalu memancarkan `hasError` saat
> jaringan putus — ia bisa menyajikan data cache atau keadaan kosong. Itu
> sebabnya tombol **Coba Lagi** dibuktikan lewat `widget_test.dart`, sedangkan
> screenshot browser membuktikan aplikasi tidak crash dan pulih setelah
> koneksi kembali.
