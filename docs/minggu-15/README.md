# Laporan Minggu 15 — Multi-Role, Deploy & Dokumentasi

**SkinCare Store** · Are Kusuma Pratiwi · 23.01.55.0014 · A1/A2DLC

Aplikasi akhir: dua peran, KPI bisnis dari data Firestore nyata, tayang publik,
dan terdokumentasi untuk UAS Minggu 16.

| Dokumen | Isi |
|---|---|
| [RBAC tiga lapis](rbac.md) | UI, layanan, dan Security Rules + alur keputusan bercatatan |
| [KPI bisnis](kpi.md) | Fungsi murni `metrik_bisnis.dart` dan delapan indikator |
| [Deploy](deploy.md) | Perintah build/deploy dan pemeriksaan hash |
| [Panduan penggunaan](panduan-penggunaan.md) | Langkah pelanggan, admin, dan aktivasi admin |
| [Daftar periksa](daftar-periksa.md) | Checkpoint pengumpulan + format demo UAS |

**URL produksi:** https://toko-skincare-fec17.web.app

**Verifikasi:** `flutter analyze` 0 error/0 warning · `flutter test` **70/70** ·
`flutter build web --release` berhasil · `uji-fitur-lengkap.js` 5/5 SESUI ·
`uji_rules.py` lolos · hosting HTTP 200 dan hash `main.dart.js` identik dengan
`build/web`.
