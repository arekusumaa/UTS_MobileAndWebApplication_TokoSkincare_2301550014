# Daftar Periksa Minggu 14

| No | Kewajiban | Bukti di proyek | Status |
|---|---|---|---|
| 1 | Tabel ≥5 test case | 8 kasus di [`tabel-uji.md`](tabel-uji.md) | ✅ |
| 2 | Empat kondisi tercakup | TC-01/04 benar, TC-02/03/05 salah, TC-06 kosong, TC-07/08 gagal | ✅ |
| 3 | Bug Log P0/P1/P2 | 6 bug di [`bug-log.md`](bug-log.md), semua fixed | ✅ |
| 4 | Bukti uji offline | `test/widget_test.dart` grup ketahanan offline (deterministik); `bukti/28-offline-tanpa-firestore.png`, `bukti/29-offline-pulih.png`, `bukti/hasil-uji-offline.json` dari URL publik | ✅ |
| 5 | Error state + tombol pemulihan | `StreamKeadaan` → **Coba Lagi**; Daftar Produk → **Reset Filter** | ✅ |
| 6 | `flutter analyze` bersih | 0 error, 0 warning | ✅ |
| 7 | `flutter test` lulus | **70/70** | ✅ |
| 8 | Minimal 2 commit ter-push | Lihat `git log` (banyak commit Minggu 9–15) | ✅ |
