import '../../data/models/order.dart';
import '../../data/models/product.dart';

/// KPI bisnis murni untuk SkinCare Store (padanan `metrik_bisnis.dart` pada
/// modul Minggu 15). Tidak bergantung pada Flutter, Firebase, maupun Provider
/// supaya bisa di-unit-test secara deterministik dari data simulasi.
class MetrikBisnis {
  const MetrikBisnis({
    required this.totalPesanan,
    required this.menunggu,
    required this.diproses,
    required this.dikirim,
    required this.selesai,
    required this.tingkatPenyelesaian,
    required this.pendapatanSelesai,
    required this.rataRataNilaiPesanan,
    required this.totalProduk,
    required this.totalStok,
    required this.stokMenipis,
    required this.stokHabis,
  });

  final int totalPesanan;
  final int menunggu;
  final int diproses;
  final int dikirim;
  final int selesai;

  /// Persentase pesanan selesai dari seluruh pesanan (0–100).
  final double tingkatPenyelesaian;

  /// Total rupiah dari pesanan yang sudah Selesai.
  final int pendapatanSelesai;

  /// Rata-rata nilai semua pesanan (0 bila belum ada pesanan).
  final double rataRataNilaiPesanan;

  final int totalProduk;
  final int totalStok;
  final int stokMenipis;
  final int stokHabis;

  String get tingkatPenyelesaianLabel =>
      '${tingkatPenyelesaian.toStringAsFixed(0)}%';

  String get pendapatanFormatted =>
      'Rp ${pendapatanSelesai.toString().replaceAllMapped(
            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
            (m) => '${m[1]}.',
          )}';
}

/// Hitung seluruh KPI dari data yang sudah ada di memori/stream.
///
/// Fungsi murni: tidak mengubah daftar input dan tidak mengakses Firestore.
MetrikBisnis hitungMetrikBisnis({
  required List<Order> pesanan,
  required List<Product> produk,
}) {
  int menghitung(OrderStatus status) =>
      pesanan.where((o) => o.status == status).length;

  final selesai = menghitung(OrderStatus.selesai);
  final totalPesanan = pesanan.length;
  final totalNilai = pesanan.fold<int>(0, (jumlah, o) => jumlah + o.total);

  return MetrikBisnis(
    totalPesanan: totalPesanan,
    menunggu: menghitung(OrderStatus.menunggu),
    diproses: menghitung(OrderStatus.diproses),
    dikirim: menghitung(OrderStatus.dikirim),
    selesai: selesai,
    tingkatPenyelesaian: totalPesanan == 0 ? 0 : (selesai / totalPesanan) * 100,
    pendapatanSelesai: pesanan
        .where((o) => o.status == OrderStatus.selesai)
        .fold<int>(0, (jumlah, o) => jumlah + o.total),
    rataRataNilaiPesanan: totalPesanan == 0 ? 0 : totalNilai / totalPesanan,
    totalProduk: produk.length,
    totalStok: produk.fold<int>(0, (jumlah, p) => jumlah + p.stok),
    stokMenipis: produk.where((p) => p.isStokMenipis).length,
    stokHabis: produk.where((p) => p.isStokHabis).length,
  );
}
