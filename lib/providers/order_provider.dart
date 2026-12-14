import 'package:flutter/material.dart';
import '../data/models/order.dart';
import '../data/models/cart_item.dart';
import '../data/data_sources/mock_order_source.dart';
import '../data/repositories/order_repository.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider({OrderRepository? source, Listenable? sync})
      : _orderSource = source ?? MockOrderSource(),
        _sync = sync {
    _orders = _orderSource.getAllOrders();
    _sync?.addListener(_onDataBerubah);
  }

  final OrderRepository _orderSource;
  final Listenable? _sync;

  List<Order> _orders = [];
  Order? _lastOrder;

  List<Order> get orders => _orders;
  Order? get lastOrder => _lastOrder;

  /// Snapshot Firestore bisa datang dari admin yang mengubah status pesanan.
  void _onDataBerubah() {
    _orders = _orderSource.getAllOrders();
    final id = _lastOrder?.id;
    if (id != null) {
      for (final o in _orders) {
        if (o.id == id) _lastOrder = o;
      }
    }
    notifyListeners();
  }

  /// Memaksa pembacaan ulang cache Firestore (dipakai tombol Refresh admin).
  void refreshData() => _onDataBerubah();

  /// Susun objek [Order] tanpa menulis ke mana pun.
  ///
  /// Minggu 10: penulisan dokumen `orders/{id}` dilakukan oleh
  /// `LayananToko.tambahPesanan()` setelah aturan bisnis lolos. Memisahkan
  /// "susun" dan "tulis" membuat form Checkout bisa menolak pesanan lebih
  /// dulu tanpa meninggalkan dokumen setengah jadi.
  Order buatOrder({
    required List<CartItem> items,
    required int total,
    required String alamat,
    String? namaPenerima,
    String? telepon,
  }) {
    final now = DateTime.now();
    // Timestamp milidetik ditambahkan supaya dua checkout berurutan tidak
    // menghasilkan id dokumen yang sama (Firestore menimpa dokumen).
    final orderId =
        'ORD-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';

    return Order(
      id: orderId,
      items: List.from(items),
      total: total,
      status: OrderStatus.menunggu,
      tanggal: now,
      alamat: alamat,
      namaPenerima: namaPenerima,
      telepon: telepon,
    );
  }

  /// Catat pesanan ke state lokal setelah dokumen berhasil ditulis layanan.
  /// Tidak menulis ulang ke repository (mencegah duplikasi `set()`).
  void catatPesananLokal(Order order) {
    _orders.removeWhere((o) => o.id == order.id);
    _orders.insert(0, order);
    _lastOrder = order;
    notifyListeners();
  }

  /// Jalur lama (kompatibel untuk kode lain / uji): susun lalu tulis.
  void createOrder({
    required List<CartItem> items,
    required int total,
    required String alamat,
    String? namaPenerima,
    String? telepon,
  }) {
    final order = buatOrder(
      items: items,
      total: total,
      alamat: alamat,
      namaPenerima: namaPenerima,
      telepon: telepon,
    );
    _orderSource.createOrder(order);
    _orders = _orderSource.getAllOrders();
    _lastOrder = order;
    notifyListeners();
  }

  /// Mengubah status pesanan. [catatan] wajib diisi admin bila ada keputusan
  /// yang perlu dibaca pelanggan (mis. alasan penolakan) dan ikut tersimpan
  /// di dokumen `orders/{id}`.
  void updateOrderStatus(
    String orderId,
    OrderStatus status, {
    String? catatan,
  }) {
    _orderSource.updateStatus(orderId, status, catatan: catatan);
    _orders = _orderSource.getAllOrders();
    if (_lastOrder?.id == orderId) {
      _lastOrder = _lastOrder!.copyWith(
        status: status,
        catatanAdmin: catatan?.trim(),
      );
    }
    notifyListeners();
  }

  List<Order> getOrdersByUser(String userId) {
    return _orderSource.getOrdersByUser(userId);
  }

  Order? getOrderById(String id) {
    return _orderSource.getOrderById(id);
  }

  @override
  void dispose() {
    _sync?.removeListener(_onDataBerubah);
    super.dispose();
  }
}
