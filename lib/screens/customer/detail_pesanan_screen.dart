import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/order.dart';
import '../../services/layanan_firestore.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/common/stream_keadaan.dart';
import '../../widgets/order/status_tracker.dart';

/// Detail satu pesanan milik pengguna yang sedang masuk.
///
/// Sumber data tetap `streamPesananSaya()` — bukan `OrderProvider` lokal —
/// sehingga perubahan status oleh admin langsung tampil dan pesanan orang lain
/// tidak bisa dibuka lewat URL.
class DetailPesananScreen extends StatefulWidget {
  const DetailPesananScreen({
    super.key,
    required this.orderId,
    this.layanan,
  });

  final String orderId;

  /// Injeksi untuk widget test tanpa Firebase.
  final LayananToko? layanan;

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  Stream<List<Order>>? _streamPesanan;
  LayananToko? _layanan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layanan ??= widget.layanan ?? context.read<LayananToko>();
    _streamPesanan ??= _layanan!.streamPesananSaya();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        leading: IconButton(
          tooltip: 'Kembali ke riwayat',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/riwayat'),
        ),
      ),
      body: StreamKeadaan<List<Order>>(
        stream: _streamPesanan ?? Stream.value(const <Order>[]),
        streamFactory: () => _layanan!.streamPesananSaya(),
        // Daftar kosong sengaja diteruskan ke builder agar pesan yang tampil
        // spesifik untuk nomor pesanan yang diminta, bukan "belum ada pesanan".
        isEmpty: (_) => false,
        builder: (context, daftar) {
          final order = daftar.where((o) => o.id == widget.orderId).toList();
          if (order.isEmpty) {
            return EmptyState(
              title: 'Pesanan tidak ditemukan',
              message: 'Nomor ${widget.orderId} bukan pesanan milik akun ini.',
              icon: Icons.search_off,
              buttonText: 'Lihat Riwayat',
              onButtonPressed: () => context.go('/riwayat'),
            );
          }
          return _isi(context, order.first);
        },
      ),
    );
  }

  Widget _isi(BuildContext context, Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gradientA, AppColors.gradientB],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pesanan Berhasil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  order.id,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
                const SizedBox(height: 2),
                Text(
                  order.tanggalFormatted,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          StatusTracker(status: order.status),
          const SizedBox(height: 18),
          // Catatan keputusan admin ("Setujui/Tolak + alasan") masuk ke sisi
          // pelanggan lewat field orders/{id}.catatanAdmin.
          if (order.catatanAdmin != null &&
              order.catatanAdmin!.trim().isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 18),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.warning),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.notes_outlined,
                          size: 18, color: AppColors.warning),
                      SizedBox(width: 8),
                      Text('Catatan dari Admin', style: AppTextStyles.subjudul),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(order.catatanAdmin!, style: AppTextStyles.keterangan),
                ],
              ),
            ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Detail Pesanan', style: AppTextStyles.subjudul),
                const SizedBox(height: 12),
                Text('Penerima: ${order.namaPenerima ?? '-'}',
                    style: AppTextStyles.keterangan),
                const SizedBox(height: 4),
                Text('Telepon: ${order.telepon ?? '-'}',
                    style: AppTextStyles.keterangan),
                const SizedBox(height: 4),
                Text('Alamat: ${order.alamat}',
                    style: AppTextStyles.keterangan),
                const Divider(height: 20),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.product.nama} x${item.quantity}',
                            style: AppTextStyles.keterangan,
                          ),
                        ),
                        Text(item.subtotalFormatted,
                            style: AppTextStyles.keterangan),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Text('Total', style: AppTextStyles.subjudul),
                    const Spacer(),
                    Text(
                      order.totalFormatted,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: 'Kembali ke Beranda',
            icon: Icons.home_outlined,
            onPressed: () => context.go('/beranda'),
          ),
          const SizedBox(height: 12),
          CustomButton(
            label: 'Lihat Riwayat Pesanan',
            type: ButtonType.secondary,
            onPressed: () => context.go('/riwayat'),
          ),
        ],
      ),
    );
  }
}
