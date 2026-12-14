# Dashboard Bisnis & KPI — Minggu 15

Fungsi murni ada di `lib/core/utils/metrik_bisnis.dart`, dipanggil dari
Dashboard Admin dan diuji terpisah di `test/metrik_bisnis_test.dart`.

| KPI | Sumber / rumus | Tampil di |
|---|---|---|
| Total Produk | jumlah dokumen `products` | Ringkasan Toko |
| Total Stok | `sum(products.stok)` | Ringkasan Toko |
| Stok Menipis | `0 < stok <= 5` | Ringkasan Toko |
| Stok Habis | `stok == 0` | Ringkasan Toko |
| Total Pesanan | jumlah dokumen `orders` yang terlihat admin | Kinerja Penjualan |
| Perlu Keputusan | jumlah pesanan `menunggu` | Kinerja Penjualan |
| Tingkat Selesai | `selesai / total_pesanan × 100%` | Kinerja Penjualan |
| Pendapatan Selesai | `sum(total)` pada pesanan `selesai` | Kinerja Penjualan |

Contoh pemakaian:

```dart
final m = hitungMetrikBisnis(
  pesanan: context.watch<OrderProvider>().orders,
  produk: context.watch<ProductProvider>().allProducts,
);
print(m.tingkatPenyelesaianLabel); // "40%"
print(m.pendapatanFormatted);      // "Rp 1.000.000"
```

Fungsi ini tidak mengakses Flutter/Firebase, sehingga regresi KPI terdeteksi
dari `flutter test` tanpa perangkat atau koneksi.

Data yang ditampilkan berasal dari Firestore sungguhan (bukan hard-code) lewat
`DataSync` dan stream `.snapshots()`; perubahan status dari Konsol Pesanan
langsung mengubah KPI.
