import 'package:flutter_test/flutter_test.dart';
import 'package:skincare_store/core/utils/metrik_bisnis.dart';
import 'package:skincare_store/data/data_sources/mock_data.dart';
import 'package:skincare_store/data/models/cart_item.dart';
import 'package:skincare_store/data/models/order.dart';
import 'package:skincare_store/data/models/product.dart';
import 'package:skincare_store/data/repositories/order_repository.dart';
import 'package:skincare_store/data/data_sources/mock_order_source.dart';

Order pesanan(String id, OrderStatus status, int total) => Order(
      id: id,
      items: [CartItem(product: MockData.products.first, quantity: 1)],
      total: total,
      status: status,
      tanggal: DateTime(2026, 12, 1),
      alamat: 'Jl. Uji No. 1, Bandung',
    );

Product produk(String id, int stok) => Product(
      id: id,
      nama: 'Produk $id',
      kategori: 'Perawatan',
      harga: 50000,
      stok: stok,
      kandunganAktif: const ['Niacinamide'],
      tipeKulitCocok: const ['Semua'],
      paoBulan: 6,
      manfaat: 'Uji',
      caraPakai: 'Uji',
    );

void main() {
  group('MetrikBisnis — KPI murni Minggu 15', () {
    test('data kosong menghasilkan seluruh nol tanpa NaN', () {
      final m = hitungMetrikBisnis(pesanan: const [], produk: const []);

      expect(m.totalPesanan, 0);
      expect(m.tingkatPenyelesaian, 0);
      expect(m.rataRataNilaiPesanan, 0);
      expect(m.pendapatanFormatted, 'Rp 0');
      expect(m.tingkatPenyelesaianLabel, '0%');
    });

    test('hitung status, persentase selesai, dan pendapatan', () {
      final m = hitungMetrikBisnis(
        pesanan: [
          pesanan('A', OrderStatus.menunggu, 100000),
          pesanan('B', OrderStatus.diproses, 200000),
          pesanan('C', OrderStatus.dikirim, 300000),
          pesanan('D', OrderStatus.selesai, 400000),
          pesanan('E', OrderStatus.selesai, 600000),
        ],
        produk: const [],
      );

      expect(m.totalPesanan, 5);
      expect(m.menunggu, 1);
      expect(m.diproses, 1);
      expect(m.dikirim, 1);
      expect(m.selesai, 2);
      expect(m.tingkatPenyelesaian, 40.0);
      expect(m.pendapatanSelesai, 1000000);
      expect(m.pendapatanFormatted, 'Rp 1.000.000');
      expect(m.rataRataNilaiPesanan, 320000.0);
    });

    test('inventaris: stok menipis dan stok habis dihitung terpisah', () {
      final m = hitungMetrikBisnis(
        pesanan: const [],
        produk: [produk('P1', 20), produk('P2', 3), produk('P3', 0)],
      );

      expect(m.totalProduk, 3);
      expect(m.totalStok, 23);
      expect(m.stokMenipis, 1);
      expect(m.stokHabis, 1);
    });
  });

  group('Keputusan admin beralasan (Minggu 15)', () {
    test('catatan ikut tersimpan saat status diubah', () {
      final OrderRepository source = MockOrderSource()
        ..createOrder(pesanan('ORD-1', OrderStatus.menunggu, 55000));

      source.updateStatus(
        'ORD-1',
        OrderStatus.dikirim,
        catatan: 'Pesanan disetujui dan dikirim hari ini',
      );

      final hasil = source.getOrderById('ORD-1')!;
      expect(hasil.status, OrderStatus.dikirim);
      expect(hasil.catatanAdmin, 'Pesanan disetujui dan dikirim hari ini');
    });
  });
}
