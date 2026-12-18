# SkinCare Store

Aplikasi toko skincare dengan pengingat PAO (Period After Opening) dan filter berdasarkan tipe kulit. Proyek individu MK Mobile and Web Application Development.

## Identitas

- **Nama:** Are Kusuma Pratiwi
- **NIM:** 23.01.55.0014
- **Kelas:** A1 / A2DLC
- **Mata Kuliah:** Mobile and Web Application Development
- **Semester:** Ganjil 2026/2027

## Deskripsi Singkat

SkinCare Store membantu pengguna menemukan produk skincare yang cocok untuk tipe kulitnya. Pengguna dapat mengisi profil kulit (tipe kulit, concern, alergi), menjelajah katalog produk, memesan produk, dan memantau status pesanan. Setiap produk dilengkapi informasi kandungan aktif dan PAO. Tersedia pula dashboard admin untuk mengelola produk dan pesanan.

## Aplikasi Online (Firebase Hosting)

- **URL utama:** https://toko-skincare-fec17.web.app
- **URL alternatif:** https://toko-skincare-fec17.firebaseapp.com
- Project Firebase: `toko-skincare-fec17` (Spark), region Firestore `asia-southeast2`
- Akun demo: `rina@mail.com` (pelanggan) dan `admin@skincare.id` (admin), password `123456`
- Cara deploy ulang: lihat [`docs/minggu-10/hosting.md`](docs/minggu-10/hosting.md)

## Teknologi

- Flutter + Dart (dijalankan di Chrome / web)
- Provider (state management)
- GoRouter (navigasi)
- **Firebase Authentication 7.0.1 + firebase_core 5.1.0** (login Email/Password, Minggu 9 — paket Spark)
- **Cloud Firestore 7.1.0 + Security Rules** (Minggu 10, branch `minggu-10-firestore`)
- Material 3 (warna primer #D95778)
- Mode data simulasi tetap tersedia lewat `--dart-define=PAKAI_MOCK=true`

## Tautan

- Desain Figma: https://www.figma.com/design/qVTUEcTMfDeced9ggBp90d/-2301550014--%E2%80%93--SkinCareStore--%E2%80%93-Wireframe?node-id=0-1&t=fjQwAe677ezcqBnl-1
- Video Guideline Dosen: https://youtu.be/zX4AaqMxp5I
- Video UTS (lengkap 6:15): [`video/out/uts-skincare-store-final.mp4`](video/out/uts-skincare-store-final.mp4)
- Proposal UTS: [`docs/uts/proposal-uts-skincare-store.docx`](docs/uts/proposal-uts-skincare-store.docx)
- **Laporan Minggu 9 (Firebase Login)**: [`docs/minggu-09/README.md`](docs/minggu-09/README.md)
- **Laporan Minggu 10 (Cloud Firestore & Security Rules)**: [`docs/minggu-10/README.md`](docs/minggu-10/README.md)
- **Laporan Minggu 14 (Pengujian & Bug Log)**: [`docs/minggu-14/README.md`](docs/minggu-14/README.md)
- **Laporan Minggu 15 (Multi-Role, Deploy & Dokumentasi)**: [`docs/minggu-15/README.md`](docs/minggu-15/README.md)
- **Panduan penggunaan UAS**: [`docs/minggu-15/panduan-penggunaan.md`](docs/minggu-15/panduan-penggunaan.md)

## Video UTS

Video presentasi UTS berdurasi **6 menit 15 detik** (1920×1080, 30 fps, narasi
Bahasa Indonesia, subtitle `.srt`), berisi enam bagian sesuai brief:

| Waktu | Bagian |
|-------|--------|
| 0:00 | **Pembuka** — nama, NIM, kelas, judul aplikasi |
| 0:17 | **Masalah & pengguna** — 4 pain point, persona Rina + admin |
| 2:01 | **Kebutuhan & prioritas fitur** — 15 halaman, 5 fitur Must, yang di-exclude |
| 2:59 | **Rancangan** — user flow, sitemap, wireframe Figma → implementasi Flutter |
| 3:52 | **Demo prototype berjalan** — 6 halaman terhubung + form tervalidasi |
| 5:51 | **Rencana teknis & penutup** — tech stack, 5 collection Firestore |

Video dibangun dari dua sumber:

1. **Slide** — [Remotion](https://www.remotion.dev/) + TTS gratis (`edge-tts`,
   suara `id-ID-GadisNeural`), sumber di [`video/src`](video/src).
2. **Demo prototype** — rekaman aplikasi Flutter web yang benar-benar berjalan,
   dikendalikan [Playwright](https://playwright.dev/) (klik mouse dan ketikan
   keyboard sungguhan). Panduan lengkap:
   [`docs/uts/panduan-demo-prototype.md`](docs/uts/panduan-demo-prototype.md).

Cara render ulang: [`video/README.md`](video/README.md).

## Cara Menjalankan

```bash
flutter pub get
firebase deploy --only firestore:rules,firestore:indexes --project toko-skincare-fec17
python scripts/promote_admin.py        # sekali saja, menjadikan akun admin
flutter run -d chrome

# atau build statis:
flutter build web --release

# mode data simulasi (UTS / screenshot, tanpa Firestore):
flutter run -d chrome --dart-define=PAKAI_MOCK=true
```

> **Mulai Minggu 9 aplikasi wajib terhubung ke Firebase.** `main.dart` memanggil
> `await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`
> sebelum `runApp`. Konfigurasi ada di `lib/firebase_options.dart` dan hanya
> diset untuk platform **web** (target praktikum = Chrome).
>
> **Branch:** seluruh pekerjaan Minggu 10–15 sudah digabung ke `main`
> (`95121be`); branch `minggu-10-firestore` tetap dipertahankan sebagai
> branch referensi. Untuk UTS, data simulasi masih diperbolehkan oleh brief.

Akun simulasi (tersimpan sungguhan di Firebase Authentication, **bukan** lagi
data di memori; password ini sengaja bukan password asli):

| Peran | Email | Password |
|-------|-------|----------|
| Admin | admin@skincare.id | 123456 |
| Pelanggan | rina@mail.com | 123456 |

Akun baru juga bisa dibuat langsung lewat tombol **Daftar** pada halaman Masuk.

## Minggu 9 — Firebase Authentication

Project Firebase `toko-skincare-fec17` (paket **Spark**, tanpa billing) sudah
terhubung. Hanya penyedia **Email/Password** yang diaktifkan. Bagian ini
mendokumentasikan kondisi **Minggu 9**; Firestore ditambahkan pada Minggu 10
(lihat bagian berikutnya).

| Yang berjalan | Ringkasan |
|---|---|
| Satu halaman dua mode | `lib/screens/auth/masuk_daftar_page.dart` (`_modeDaftar`) — Masuk & Daftar, form tervalidasi, `obscureText`, tombol nonaktif saat proses |
| Auth gate | `StreamBuilder<User?>` pada `authStateChanges()` + `GoRouterRefreshStream` → redirect otomatis, tanpa `Navigator` |
| Halaman publik | Hanya `/login` dan `/register`; 13 halaman lain tertutup bagi yang belum masuk |
| Sesi | Bertahan setelah refresh browser; tombol **Keluar** di app bar Beranda & Dashboard Admin |
| Pesan kesalahan | 10 kode `FirebaseAuthException` diterjemahkan ke Bahasa Indonesia; kode kredensial disamakan agar tidak membocorkan email terdaftar |

**Verifikasi**: `flutter analyze` 0 error/0 warning · `flutter test` 13 lulus ·
`flutter build web --release` berhasil · **9 kasus uji integrasi di Chrome: 9 SESUI**.

Dokumentasi lengkap: [tabel uji 9 kasus](docs/minggu-09/tabel-uji-login.md),
[setup Firebase](docs/minggu-09/setup-firebase.md),
[refleksi](docs/minggu-09/refleksi.md),
[daftar periksa](docs/minggu-09/daftar-periksa.md),
[bukti screenshot](docs/minggu-09/bukti/).

Untuk mengulang uji login otomatis:

```bash
# dari root project — server dengan header anti-cache (direkomendasikan)
python scripts/serve_web_no_cache.py
# terminal lain:
cd video && node scripts/uji-login-m9.js
```

> Kalau tampilan terasa tidak berubah setelah rebuild, gunakan server di atas
> lalu buka `http://127.0.0.1:8137` dengan **Ctrl+Shift+R** (hard reload),
> atau buka jendela incognito. Browser dapat menyimpan `main.dart.js` lama.

## Minggu 10 — Cloud Firestore: Collection, Tambah & Tampilkan Data

Branch `minggu-10-firestore` mengganti `MockDataSource` dengan
`FirestoreDataSource` untuk **5 collection**: `users`, `products`,
`skin_profiles`, `orders`, `carts`. Peran admin kini dibaca dari dokumen
`users/{uid}`, bukan lagi email hard-code.

| Yang berjalan | Ringkasan |
|---|---|
| Arsitektur | Cache lokal + listener `snapshots()` realtime + optimistic write — **15 halaman UI tidak diubah** |
| Dependency injection | `lib/data/app_repositories.dart` → `firestore()` / `mock()` / `custom()`; `DataSync` menyegarkan semua Provider |
| **Lapisan modul resmi** | `lib/services/layanan_firestore.dart` → `LayananToko` / `LayananFirestore` / `LayananMemori`; `StreamBuilder` + `.snapshots()` di Beranda, Daftar Produk, Riwayat Pesanan |
| **Create & Read** | Form Profil Kulit → `skin_profiles/{uid}`; Checkout → `orders/{id}` |
| **CRUD produk admin** | Pintasan langsung: Beranda → panel **Alat Administrasi** (**Tambah / Edit / Hapus Produk**), tombol AppBar **Kelola Produk**, menu sidebar/bottom nav, atau Akun → **Kelola Produk**. Lanjutan: Dashboard Admin → Kelola Produk → panel **Katalog Produk** (statistik + tombol **+ Tambah Produk Baru**), pencarian, filter kategori, urutan, Refresh, serta tombol **Edit**/**Hapus** per baris; semuanya menulis/delete dokumen `products` di Firestore, hanya admin yang diizinkan |
| **Pelanggan — detail pesanan** | Riwayat → **Lihat Detail & Status** membuka `/riwayat/:id` dari `streamPesananSaya()`; status tracker 4 tahap tampil realtime dan pesanan orang lain tidak bisa dibuka lewat URL |
| **Pelanggan — profil** | Akun → **Ubah Profil**: nama, telepon, alamat tersimpan di `users/{uid}` dan otomatis mengisi form checkout |
| **Admin — konsol pesanan** | Dashboard → Kelola Pesanan: statistik, pencarian, filter status, Refresh, dan ubah status (Menunggu → Diproses → Dikirim → Selesai) |
| **Gerbang admin** | Halaman `/admin/*` hanya untuk admin; pelanggan melihat "Akses Ditolak" meski mengetik URL langsung |
| **Aturan bisnis** | `cekAturanPesanan()` menolak stok kurang & pesanan identik yang masih `Menunggu` sebelum dokumen ditulis |
| Keamanan | [`firestore.rules`](firestore.rules): default-deny, wajib login, isolasi per `uid`, validasi bentuk dokumen, `role` hanya bisa diubah admin; pemilik hanya boleh mengubah nama/telepon/alamat sendiri |
| Admin | `python scripts/promote_admin.py` menaikkan peran lewat kredensial pemilik project (klien tidak bisa mengangkat diri sendiri) |
| Seed | Login admin pertama mengisi 10 produk contoh bila `products` kosong |
| Mode simulasi | `--dart-define=PAKAI_MOCK=true` tetap tersedia untuk UTS |
| **Tampilan** | Tema global diperbarui: AppBar melengkung, kartu gradien & bayangan, kartu produk berwarna per kategori, hero Beranda, header Akun, dashboard admin responsif, dan halaman Kelola Produk lengkap dengan pencarian/filter/CRUD |

**Verifikasi**: `flutter analyze` 0 error/0 warning · `flutter test` **70/70** ·
`flutter build web --release` berhasil · **uji Rules 17/17 SESUI** ·
**uji integrasi Chrome 8/8 + 10/10 + 5/5 + 5/5 SESUI** (10 kasus resmi modul:
Create `skin_profiles`/`orders`, Read realtime, penolakan duplikat, persistensi
F5, isolasi pengguna; 5 kasus CRUD produk admin; 5 kasus fitur lengkap dua
peran; 0 console error). Aplikasi sudah di-deploy ke Firebase Hosting.

Dokumentasi lengkap: [pemetaan modul resmi](docs/minggu-10/modul-resmi.md),
[README Minggu 10](docs/minggu-10/README.md),
[setup Firestore](docs/minggu-10/setup-firestore.md),
[struktur database](docs/minggu-10/struktur-database.md),
[keputusan keamanan](docs/minggu-10/keputusan-keamanan.md),
[perubahan kode](docs/minggu-10/perubahan-kode.md),
[tabel uji 10 kasus](docs/minggu-10/tabel-uji.md),
[refleksi](docs/minggu-10/refleksi.md),
[daftar periksa](docs/minggu-10/daftar-periksa.md),
[panduan hosting](docs/minggu-10/hosting.md),
[bukti](docs/minggu-10/bukti/).

> Bukti **Firebase Console** sudah lengkap (18 Desember 2026):
> [Authentication → Users](docs/minggu-09/bukti/11-firebase-console-users.png),
> [Firestore Data](docs/minggu-10/bukti/20-firestore-console-data.png), dan
> [Firestore Rules](docs/minggu-10/bukti/21-firestore-console-rules.png).
> `bukti/19-isi-collection.png` dirakit dari Firestore REST API dan **bukan**
> screenshot Console.

## Minggu 14 & 15 — Siap UAS

| Yang ditambahkan | Ringkasan |
|---|---|
| **Ketahanan offline (M14)** | `StreamKeadaan` menampilkan galat + tombol **Coba Lagi**; `ValueKey(_percobaan)` dan `streamFactory` membuka ulang langganan Firestore. Daftar Produk punya **Reset Filter**. `LayananMemori.aturSimulasiGagal()` mengunci regresi secara deterministik. |
| **Bug Log & 4 kondisi uji (M14)** | 8 test case mencakup input benar, salah, data kosong, dan koneksi gagal; 6 bug P0/P1/P2 tercatat dan selesai. |
| **RBAC tiga lapis (M15)** | UI (`AdminGuard`), layanan (`tentukanRole()`), dan `firestore.rules`. Klien tidak bisa mengangkat diri menjadi admin; promosi lewat Console atau `promote_admin.py`. |
| **Keputusan admin beralasan (M15)** | Ubah status pesanan wajib catatan ≥5 karakter. Catatan tersimpan di `orders/{id}.catatanAdmin` dan tampil di detail pesanan pelanggan (padanan alur Setujui/Tolak + alasan). |
| **KPI bisnis (M15)** | Fungsi murni `lib/core/utils/metrik_bisnis.dart`: total pesanan, perlu keputusan, tingkat selesai, pendapatan, stok menipis/habis. Dashboard Admin memakai data Firestore nyata. |
| **Deploy (M15)** | `firebase.json` memuat SPA rewrite `** → /index.html`; web tayang di https://toko-skincare-fec17.web.app dengan Rules ter-deploy. |

Dokumentasi: [Minggu 14](docs/minggu-14/README.md) ·
[tabel 8 uji](docs/minggu-14/tabel-uji.md) ·
[bug log](docs/minggu-14/bug-log.md) ·
[Minggu 15](docs/minggu-15/README.md) ·
[RBAC](docs/minggu-15/rbac.md) ·
[KPI](docs/minggu-15/kpi.md) ·
[deploy](docs/minggu-15/deploy.md) ·
[daftar periksa UAS](docs/minggu-15/daftar-periksa.md).

### Panduan singkat UAS

- Pelanggan: `rina@mail.com` / `123456` — Beranda → Profil Kulit → Produk →
  Keranjang → Checkout → Riwayat → **Lihat Detail & Status**.
- Admin: `admin@skincare.id` / `123456` — Dashboard → Kelola Pesanan → ubah
  status dengan catatan → pelanggan melihat catatan secara realtime.
- Akun lain menjadi admin dengan mengubah `users/{uid}.role` di Firebase
  Console atau `python scripts/promote_admin.py`.
- Demo sebaiknya memakai jendela Incognito dan Ctrl+Shift+R bila tampilan lama
  masih tersimpan.

## Screenshot

### Beranda

![Beranda](docs/screenshot-beranda.png)

### Form Checkout dengan Validasi

![Checkout](docs/screenshot-checkout.png)

## Struktur Project

```
lib/
├── core/           # Theme, constants, utils (validators, validasi_auth)
├── data/           # Models, repositories, data sources (mock + firestore), app_repositories.dart
├── providers/      # State management (Provider) — disuntikkan dari AppRepositories
├── services/       # layanan_firestore.dart (LayananToko / Firestore / Memori)
├── screens/        # UI (auth, customer, admin)
│   └── auth/       # masuk_daftar_page.dart, cek_status_login.dart
├── widgets/        # Reusable widgets (termasuk stream_keadaan.dart)
├── router/         # GoRouter + go_router_refresh_stream.dart
├── firebase_options.dart  # DefaultFirebaseOptions.currentPlatform (web)
└── main.dart              # Firebase.initializeApp + AppRepositories + LayananToko + MultiProvider

(root project)
├── firestore.rules        # Aturan keamanan Firestore
├── firestore.indexes.json # Daftar index (kosong)
├── firebase.json          # Konfigurasi FlutterFire + referensi rules
├── scripts/               # promote_admin.py, uji_rules.py, verifikasi_data.py
└── video/scripts/         # uji-firestore-m10.js, uji-modul-m10.js, buat-bukti-data.js
```

### Halaman yang Dibangun (15 halaman)

**Pelanggan (11 halaman):**
- Login, Register
- Beranda, Daftar Produk, Detail Produk
- Keranjang, Checkout, Status Pesanan, Riwayat Pesanan
- Profil Kulit, Akun

**Admin (4 halaman):**
- Dashboard Admin, Kelola Produk, Form Produk, Kelola Pesanan

### Navigasi

- **Mobile (<600px)**: Bottom NavigationBar (Beranda, Produk, Keranjang, Akun)
- **Web (>=600px)**: NavigationRail sidebar (responsive)

### Form & Validasi

- **Masuk / Daftar** (satu halaman dua mode, Minggu 9): email + password (format email, minimal 6 karakter); mode Daftar menambah nama lengkap dan ulangi password. Pesan kesalahan Firebase tampil sebagai banner merah yang menetap.
- **Checkout**: nama penerima, telepon, alamat (validasi wajib, format angka, minimal 10 karakter)
- **Profil Kulit**: tipe kulit (ChoiceChip), concern (FilterChip), alergi (text)
- **Form Produk**: nama, kategori (dropdown), harga, stok (angka), kandungan aktif, tipe kulit cocok, PAO (dropdown), manfaat, cara pakai

Semua form menggunakan:
- `GlobalKey<FormState>` untuk validasi
- `autovalidateMode: AutovalidateMode.onUserInteraction`
- Pesan kesalahan spesifik di dekat kolom
- `SnackBar` untuk pesan status berhasil/gagal
- `hideCurrentSnackBar()` sebelum menampilkan SnackBar baru

## Status Pengembangan

- [x] Fase 1 — Layar inti pelanggan (Login, Beranda, Daftar Produk, Detail Produk, Keranjang, Checkout, Status Pesanan)
- [x] Fase 2 — Layar pelengkap (Register, Akun, Profil Kulit, Riwayat Pesanan)
- [x] Fase 3 — Layar admin (Dashboard, Kelola Produk, Form Produk, Kelola Pesanan)
- [x] Fase 4 — Responsive web (bottom nav mobile ↔ sidebar web)
- [x] Fase 5 — Form validasi & state sederhana (Minggu 7)
- [x] Fase 6a — **Firebase Authentication** (Minggu 9): daftar/masuk/keluar, auth gate, sesi, pesan kesalahan
- [x] Fase 6b — **Cloud Firestore** (Minggu 10, branch `minggu-10-firestore`): 5 collection `users`, `products`, `skin_profiles`, `orders`, `carts` + Security Rules aman
- [x] Fase 7 — **Pengujian & ketahanan** (Minggu 14): 8 test case / 4 kondisi, Bug Log, Coba Lagi + Reset Filter
- [x] Fase 8 — **Multi-role, KPI & deploy publik** (Minggu 15): RBAC tiga lapis, keputusan bercatatan, dashboard KPI, Firebase Hosting
