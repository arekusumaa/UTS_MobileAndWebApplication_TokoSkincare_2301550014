import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/order.dart';
import '../../providers/order_provider.dart';
import '../../widgets/common/admin_guard.dart';

/// Konsol pesanan admin: statistik, pencarian, filter status, dan ubah status.
///
/// Status berasal dari cache Firestore yang diperbarui oleh `DataSync`,
/// sehingga perubahan dari perangkat lain tetap tampil. Tombol Refresh
/// tersedia bila koneksi sempat terputus.
class KelolaPesananScreen extends StatefulWidget {
  const KelolaPesananScreen({super.key});

  @override
  State<KelolaPesananScreen> createState() => _KelolaPesananScreenState();
}

class _KelolaPesananScreenState extends State<KelolaPesananScreen> {
  final _cariController = TextEditingController();
  OrderStatus? _filterStatus;

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  bool get _adaFilter =>
      _cariController.text.trim().isNotEmpty || _filterStatus != null;

  static Color statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.menunggu:
        return AppColors.warning;
      case OrderStatus.diproses:
        return Colors.blue;
      case OrderStatus.dikirim:
        return Colors.purple;
      case OrderStatus.selesai:
        return AppColors.success;
    }
  }

  List<Order> _terfilter(List<Order> semua) {
    final cari = _cariController.text.trim().toLowerCase();
    final hasil = semua.where((o) {
      final cocokStatus = _filterStatus == null || o.status == _filterStatus;
      final cocokCari = cari.isEmpty ||
          o.id.toLowerCase().contains(cari) ||
          (o.namaPenerima ?? '').toLowerCase().contains(cari) ||
          (o.telepon ?? '').toLowerCase().contains(cari) ||
          o.alamat.toLowerCase().contains(cari);
      return cocokStatus && cocokCari;
    }).toList();
    hasil.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return hasil;
  }

  void _resetFilter() {
    setState(() {
      _cariController.clear();
      _filterStatus = null;
    });
  }

  void _refresh(BuildContext context) {
    context.read<OrderProvider>().refreshData();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      const SnackBar(content: Text('Data pesanan disegarkan')),
    );
  }

  /// Setiap keputusan wajib disertai catatan ≥5 karakter. Catatan itu
  /// dikirim ke sisi pelanggan lewat field `catatanAdmin` pada `orders/{id}`
  /// (padanan alur Setujui/Tolak + alasan pada modul Minggu 15).
  Future<void> _ubahStatus(
    BuildContext context,
    Order order,
    OrderStatus status,
  ) async {
    if (order.status == status) return;
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final messenger = ScaffoldMessenger.of(context);

    final disimpan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Ubah status → ${status.label}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pesanan ${order.id}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: controller,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Catatan untuk pelanggan',
                  hintText: 'Contoh: Pesanan disetujui, akan dikirim hari ini',
                  border: OutlineInputBorder(),
                ),
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  final teks = value?.trim() ?? '';
                  if (teks.isEmpty) return 'Catatan wajib diisi';
                  if (teks.length < 5) return 'Minimal 5 karakter';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan Keputusan'),
          ),
        ],
      ),
    );

    if (disimpan != true || !context.mounted) {
      controller.dispose();
      return;
    }
    context.read<OrderProvider>().updateOrderStatus(
          order.id,
          status,
          catatan: controller.text.trim(),
        );
    controller.dispose();
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
          content: Text('${order.id} → ${status.label} · catatan terkirim')),
    );
  }

  @override
  Widget build(BuildContext context) =>
      AdminGuard(child: _buildHalaman(context));

  Widget _buildHalaman(BuildContext context) {
    final semua = context.watch<OrderProvider>().orders;
    final tampil = _terfilter(semua);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Pesanan'),
        leading: IconButton(
          tooltip: 'Kembali ke Dashboard Admin',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/admin'),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh data pesanan',
            icon: const Icon(Icons.refresh),
            onPressed: () => _refresh(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(
              AppConstants.margin,
              AppConstants.margin,
              AppConstants.margin,
              12,
            ),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.backgroundSecondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.receipt_long,
                        color: AppColors.primary, size: 22),
                    SizedBox(width: 10),
                    Text('Semua Pesanan', style: AppTextStyles.subjudul),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _statChip(
                      '${semua.length}',
                      'Total',
                      AppColors.primary,
                      Icons.shopping_bag_outlined,
                    ),
                    _statChip(
                      '${semua.where((o) => o.status == OrderStatus.menunggu).length}',
                      'Menunggu',
                      AppColors.warning,
                      Icons.schedule,
                    ),
                    _statChip(
                      '${semua.where((o) => o.status == OrderStatus.diproses).length}',
                      'Diproses',
                      Colors.blue,
                      Icons.engineering_outlined,
                    ),
                    _statChip(
                      '${semua.where((o) => o.status == OrderStatus.selesai).length}',
                      'Selesai',
                      AppColors.success,
                      Icons.check_circle_outline,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: AppConstants.margin),
            child: Column(
              children: [
                TextField(
                  controller: _cariController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Cari nomor, nama, telepon, atau alamat…',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _cariController.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Hapus pencarian',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _cariController.clear();
                              setState(() {});
                            },
                          ),
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.surface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: _filterStatus == null,
                        onSelected: (_) => setState(() => _filterStatus = null),
                        selectedColor: AppColors.primaryLight,
                      ),
                      const SizedBox(width: 8),
                      ...OrderStatus.values.map((status) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(status.label),
                              selected: _filterStatus == status,
                              onSelected: (_) =>
                                  setState(() => _filterStatus = status),
                              selectedColor: AppColors.primaryLight,
                            ),
                          )),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Menampilkan ${tampil.length} dari ${semua.length} pesanan',
                      style: AppTextStyles.caption,
                    ),
                    const Spacer(),
                    if (_adaFilter)
                      TextButton.icon(
                        onPressed: _resetFilter,
                        icon:
                            const Icon(Icons.filter_alt_off_outlined, size: 16),
                        label: const Text('Reset filter'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: tampil.isEmpty
                ? _emptyState(semua.isEmpty)
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.margin,
                      4,
                      AppConstants.margin,
                      AppConstants.margin,
                    ),
                    itemCount: tampil.length,
                    itemBuilder: (context, index) =>
                        _pesananCard(context, tampil[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(String nilai, String label, Color warna, IconData ikon) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, color: warna, size: 19),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nilai,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: warna,
                ),
              ),
              Text(label, style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pesananCard(BuildContext context, Order order) {
    final warna = statusColor(order.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: warna.withValues(alpha: 0.15),
          child: Icon(Icons.receipt_long_outlined, color: warna, size: 20),
        ),
        title: Text(
          order.id,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${order.tanggalFormatted} • ${order.namaPenerima ?? '-'} • ${order.itemCount} item',
          style: AppTextStyles.caption,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(order.totalFormatted,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                )),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                order.status.label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: warna,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama: ${order.namaPenerima ?? '-'}',
                    style: AppTextStyles.keterangan),
                Text('Telepon: ${order.telepon ?? '-'}',
                    style: AppTextStyles.keterangan),
                Text('Alamat: ${order.alamat}',
                    style: AppTextStyles.keterangan),
                const SizedBox(height: 8),
                ...order.items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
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
                const Divider(),
                Row(
                  children: [
                    const Text('Total', style: AppTextStyles.subjudul),
                    const Spacer(),
                    Text(order.totalFormatted,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        )),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Ubah status:', style: AppTextStyles.subjudul),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: OrderStatus.values.map((status) {
                    final aktif = order.status == status;
                    return Tooltip(
                      message: 'Tandai ${status.label}',
                      child: ChoiceChip(
                        label: Text(status.label),
                        selected: aktif,
                        onSelected: (_) => _ubahStatus(context, order, status),
                        selectedColor: statusColor(status),
                        labelStyle: TextStyle(
                          color: aktif ? Colors.white : AppColors.textPrimary,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(bool benarBenarKosong) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              benarBenarKosong ? Icons.receipt_long_outlined : Icons.search_off,
              size: 56,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              benarBenarKosong
                  ? 'Belum ada pesanan masuk'
                  : 'Pesanan tidak ditemukan',
              style: AppTextStyles.subjudul,
            ),
            const SizedBox(height: 4),
            Text(
              benarBenarKosong
                  ? 'Pesanan pelanggan akan muncul di sini secara realtime.'
                  : 'Coba nomor pesanan, nama, atau filter status lain.',
              style: AppTextStyles.keterangan,
              textAlign: TextAlign.center,
            ),
            if (_adaFilter) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _resetFilter,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Reset filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
