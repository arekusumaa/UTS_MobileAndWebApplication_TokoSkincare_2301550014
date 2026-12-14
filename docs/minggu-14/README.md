# Laporan Minggu 14 — Pengujian & Bug Log

**SkinCare Store** · Are Kusuma Pratiwi · 23.01.55.0014 · A1/A2DLC

Fase Validate membuktikan aplikasi tahan terhadap empat kondisi uji, bukan
hanya jalur sukses.

## Isi paket

- [Tabel 8 test case + 4 kondisi](tabel-uji.md)
- [Bug Log P0/P1/P2](bug-log.md)
- [Refleksi](refleksi.md)
- [Daftar periksa](daftar-periksa.md)
- [Bukti](bukti/)

## Ringkasan

| Item | Hasil |
|---|---|
| Test case | 8 (minimal 5) |
| Kondisi uji | input benar, input salah, data kosong, koneksi gagal |
| Bug tercatat | 6 (P0: 1, P1: 3, P2: 2), semuanya fixed |
| `flutter test` | 70/70 lulus |
| `flutter analyze` | 0 error, 0 warning |

## Cara mengulang

```bash
cd D:\dev\tokoskincare
NO_PROXY=localhost,127.0.0.1,::1 flutter test --no-pub
python scripts/serve_web_no_cache.py
# terminal lain
node video/scripts/uji-crud-produk.js
node video/scripts/uji-fitur-lengkap.js
node video/scripts/uji-offline.js       # bukti offline dari URL publik
```
