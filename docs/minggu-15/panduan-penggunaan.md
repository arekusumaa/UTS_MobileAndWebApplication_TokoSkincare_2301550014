# Panduan Penggunaan — Minggu 15

## Buka aplikasi

https://toko-skincare-fec17.web.app

Gunakan jendela Incognito bila browser menyimpan berkas lama, lalu tekan
Ctrl+Shift+R.

| Peran | Email | Password |
|---|---|---|
| Pelanggan | `rina@mail.com` | `123456` |
| Admin | `admin@skincare.id` | `123456` |

## Alur pelanggan

1. **Masuk / Daftar** — email + password; validasi langsung terlihat bila salah.
2. **Beranda** — sapaan realtime, pencarian, rekomendasi berdasarkan profil kulit.
3. **Profil Kulit** — isi tipe kulit, concern, alergi; tersimpan di `skin_profiles/{uid}`.
4. **Daftar Produk** — cari kata kunci, filter kategori/tipe kulit, **Reset Filter** bila kosong.
5. **Detail Produk → Keranjang → Checkout** — isi nama, telepon, alamat; otomatis terisi dari Ubah Profil.
6. **Riwayat Pesanan** — buka **Lihat Detail & Status** untuk status tracker realtime dan catatan admin.
7. **Akun → Ubah Profil** — perbarui nama/telepon/alamat; `uid`, email, dan role tidak bisa diubah.
8. Jika koneksi putus, muncul pesan galat + **Coba Lagi**; tidak perlu reload.

## Alur admin

1. **Masuk** sebagai `admin@skincare.id`. Badge "Admin" dan menu admin tampil.
2. **Dashboard Admin** — Ringkasan Toko dan Kinerja Penjualan dari data Firestore nyata.
3. **Kelola Produk** — **+ Tambah Produk Baru**, **Edit**, **Hapus**; ada pencarian, filter kategori, urutan, dan Refresh.
   Pintasan cepat juga tersedia di panel **Alat Administrasi** Beranda dan menu Akun.
4. **Kelola Pesanan** — cari nomor/nama/telepon/alamat, filter status, lalu ubah status.
   Setiap perubahan **wajib** disertai catatan minimal 5 karakter; catatan langsung terbaca pelanggan.
5. **Gerbang admin** — bila pelanggan mengetik `/admin/*`, muncul halaman "Akses Ditolak".

## Menjadikan akun lain sebagai admin

Ubah field `role` dokumen `users/{uid}` menjadi `admin` di Firebase Console,
atau jalankan:

```bash
python scripts/promote_admin.py
```

Klien tidak bisa melakukan ini: Rules memaksa peran baru selalu `pelanggan`.
