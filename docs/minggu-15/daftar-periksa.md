# Daftar Periksa Minggu 15 — Siap UAS

| No | Kewajiban | Bukti | Status |
|---|---|---|---|
| 1 | Sisa bug P0/P1 Minggu 14 selesai | [`../minggu-14/bug-log.md`](../minggu-14/bug-log.md), 0 bug P0/P1 tersisa | ✅ |
| 2 | Multi-role Pemohon/Pelanggan & Admin + alur keputusan berjalan | [`rbac.md`](rbac.md), `uji-fitur-lengkap.js` 5/5 | ✅ |
| 3 | Dashboard bisnis aktif dari data nyata | [`kpi.md`](kpi.md), `metrik_bisnis_test.dart` | ✅ |
| 4 | `firestore.rules` RBAC ter-deploy | `firebase deploy`, `uji_rules.py` | ✅ |
| 5 | Tautan `*.web.app` aktif & teruji | https://toko-skincare-fec17.web.app, HTTP 200, hash cocok | ✅ |
| 6 | README lengkap + test lulus + commit ter-push | README root, **70/70 test**, `git log` | ✅ |
| 7 | SPA rewrite terpasang | `firebase.json` → `** → /index.html` | ✅ |
| 8 | Panduan pakai per peran + aktivasi admin | [`panduan-penggunaan.md`](panduan-penggunaan.md) | ✅ |

## Format demo UAS Minggu 16

- Demo alur **Pelanggan → Admin → Pelanggan**: checkout → admin ubah status
  dengan catatan → pelanggan lihat status & catatan.
- Demo langsung dari URL `https://toko-skincare-fec17.web.app`.
- Tunjukkan validasi salah (login/checkout) dan pencarian/filter produk.
- Tunjukkan Dashboard Bisnis dan data nyata di Firestore Console.
- Serahkan repo GitHub, laporan, test case, dan jawab Q&A individu.
