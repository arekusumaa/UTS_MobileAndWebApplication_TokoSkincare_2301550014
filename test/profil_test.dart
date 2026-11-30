import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:skincare_store/data/data_sources/mock_data.dart';
import 'package:skincare_store/data/models/app_user.dart';
import 'package:skincare_store/data/models/cart_item.dart';
import 'package:skincare_store/data/models/order.dart';
import 'package:skincare_store/screens/customer/detail_pesanan_screen.dart';
import 'package:skincare_store/services/layanan_firestore.dart';

void main() {
  const profil = AppUser(
    id: 'U01',
    nama: 'Rina',
    email: 'rina@mail.com',
    role: 'pelanggan',
  );

  group('Profil pelanggan', () {
    test('copyWith mengubah kontak tanpa mengubah role', () {
      final baru = profil.copyWith(
        nama: 'Rina Update',
        telepon: '081234567890',
        alamat: 'Jl. Uji',
      );
      expect(baru.nama, 'Rina Update');
      expect(baru.telepon, '081234567890');
      expect(baru.alamat, 'Jl. Uji');
      expect(baru.role, 'pelanggan');
      expect(baru.email, 'rina@mail.com');
    });

    test('simpanProfil_LAYANAN_MEMORI_memperbarui_stream', () async {
      final layanan = LayananMemori(profil: profil, tunda: Duration.zero);
      final stream = layanan.streamProfilSaya();
      final pertama = await stream.first;
      expect(pertama?.telepon, '');

      await layanan.simpanProfil(
        nama: 'Rina Update',
        telepon: '081234567890',
        alamat: 'Jl. Uji',
      );
      final setelah = await layanan.streamProfilSaya().first;
      expect(setelah?.nama, 'Rina Update');
      expect(setelah?.telepon, '081234567890');
      expect(setelah?.alamat, 'Jl. Uji');
      expect(setelah?.role, 'pelanggan');
    });
  });

  group('Detail pesanan', () {
    testWidgets('hanya menampilkan pesanan milik sendiri', (tester) async {
      final pesanan = Order(
        id: 'ORD-SAYA',
        items: [CartItem(product: MockData.products[0], quantity: 1)],
        total: 55000,
        status: OrderStatus.dikirim,
        tanggal: DateTime(2026, 11, 30),
        alamat: 'Jl. Uji',
        namaPenerima: 'Rina',
        telepon: '081234567890',
      );
      final layanan = LayananMemori(
        pesanan: [pesanan],
        profil: profil,
        tunda: Duration.zero,
      );

      await tester.pumpWidget(MaterialApp(
        home: Provider<LayananToko>.value(
          value: layanan,
          child: const DetailPesananScreen(orderId: 'ORD-SAYA'),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('ORD-SAYA'), findsOneWidget);
      expect(find.text('Status Pengiriman'), findsOneWidget);
      expect(find.text('Dikirim'), findsWidgets);
    });

    testWidgets('pesanan orang lain ditolak', (tester) async {
      final layanan = LayananMemori(profil: profil, tunda: Duration.zero);
      await tester.pumpWidget(MaterialApp(
        home: Provider<LayananToko>.value(
          value: layanan,
          child: const DetailPesananScreen(orderId: 'ORD-ORANG-LAIN'),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('Pesanan tidak ditemukan'), findsOneWidget);
    });
  });
}
