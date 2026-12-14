# Deploy & Verifikasi Rilis — Minggu 15

## Konfigurasi

- `firebase.json` → `hosting.public = build/web`, rewrites `** → /index.html`
  (mencegah 404 saat refresh rute GoRouter), dan referensi `firestore.rules`
  + `firestore.indexes.json`.
- Project Firebase: `toko-skincare-fec17` (Spark).
- URL: **https://toko-skincare-fec17.web.app**
- Login Email/Password sudah aktif di Firebase Authentication.

## Urutan deploy

```bash
cd D:\dev\tokoskincare
flutter analyze
NO_PROXY=localhost,127.0.0.1,::1 flutter test --no-pub
flutter build web --release
firebase deploy --only firestore:rules,firestore:indexes,hosting --project toko-skincare-fec17
```

## Cek setelah deploy

```bash
curl -I https://toko-skincare-fec17.web.app/
curl -s -L https://toko-skincare-fec17.web.app/main.dart.js | sha256sum
sha256sum build/web/main.dart.js
```

Kedua hash harus identik. Buka URL di Incognito, uji login kedua peran,
refresh halaman `/riwayat/:id` (tidak boleh 404), lalu uji kondisi salah dan
pencarian/filter.

Panduan lebih rinci: [`../minggu-10/hosting.md`](../minggu-10/hosting.md).
