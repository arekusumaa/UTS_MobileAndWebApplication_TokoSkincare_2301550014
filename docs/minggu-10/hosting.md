# Deploy SkinCare Store ke Firebase Hosting

Aplikasi ini sudah live di:

- **https://toko-skincare-fec17.web.app**
- https://toko-skincare-fec17.firebaseapp.com

Keduanya melayani berkas yang sama dari `build/web`.

## 1. Konfigurasi

`firebase.json` sudah berisi:

```json
{
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [{ "source": "**", "destination": "/index.html" }],
    "headers": [
      {
        "source": "**/*.@(js|json)",
        "headers": [{ "key": "Cache-Control", "value": "public, max-age=300" }]
      }
    ]
  }
}
```

`rewrites` memastikan rute GoRouter tidak 404 saat di-refresh. `flutter_web`
memakai rute hash (`#/beranda`), jadi rewrite ini bersifat pengaman.

## 2. Deploy ulang

Dari root project:

```bash
cd D:\dev\tokoskincare

# 1. Pastikan login Firebase masih aktif
firebase login:list
firebase firestore:databases:list --project toko-skincare-fec17

# 2. Build rilis terbaru
flutter build web --release

# 3. Deploy aturan + web sekaligus
firebase deploy --only firestore:rules,firestore:indexes,hosting --project toko-skincare-fec17
```

Output sukses akan menampilkan:

```text
+ Deploy complete!
Hosting URL: https://toko-skincare-fec17.web.app
```

Bila hanya ingin mengganti tampilan tanpa mengubah aturan:

```bash
firebase deploy --only hosting --project toko-skincare-fec17
```

## 3. Verifikasi setelah deploy

```bash
curl -I https://toko-skincare-fec17.web.app
curl -s https://toko-skincare-fec17.web.app/main.dart.js | sha256sum
sha256sum build/web/main.dart.js
```

Kedua hash harus sama. Bila browser masih menampilkan tampilan lama, tekan
**Ctrl+Shift+R** (hard reload). Header cache 5 menit sengaja dipakai agar
kunjungan berikutnya cepat, tetapi masih memungkinkan pembaruan.

## 4. Yang perlu diperhatikan sebelum dipakai banyak orang

1. **Demo vs produksi.** Project masih memakai paket Spark dan aturan Firestore
   yang mengizinkan pelanggan **menurunkan stok** saat checkout karena tidak
   ada Cloud Functions. Untuk produksi, pindahkan pengurangan stok ke transaksi
   server-side. Lihat `keputusan-keamanan.md`.
2. **Admin dibuat manual.** Role admin tidak bisa diberikan dari aplikasi.
   Gunakan `scripts/promote_admin.py` atau Firebase Console.
3. **Autentikasi.** Email/Password sudah aktif. Belum ada forgot-password,
   verifikasi email, atau login provider lain.
4. **Penyimpanan gambar.** Produk masih memakai ilustrasi graden, bukan upload
   gambar dari Cloud Storage.
5. **Notifikasi.** Perubahan status pesanan tampil realtime saat halaman
   dibuka, tetapi belum ada push notification.

Semua batasan di atas **tidak menghalangi** aplikasi untuk dibuka dan
didemon-strasikan secara online; keduanya sudah tercatat agar tidak
disangka sudah produksi-ready.
