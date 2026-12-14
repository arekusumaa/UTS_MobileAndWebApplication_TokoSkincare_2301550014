import 'package:flutter/material.dart';
import 'empty_state.dart';

/// Menangani keadaan `StreamBuilder` dengan tombol pemulihan.
///
/// 1. `ConnectionState.waiting` → indikator loading.
/// 2. `snapshot.hasError`       → pesan ramah + tombol **Coba Lagi**.
/// 3. data kosong               → `EmptyState` (opsional aksi Reset Filter).
/// 4. data tersedia             → [builder].
///
/// Pola Minggu 14 (BUG-01/BUG-03): [ValueKey] pada `StreamBuilder` memaksa
/// langganan dibuka ulang saat pengguna menekan **Coba Lagi**, sehingga
/// koneksi yang pulih langsung terbaca tanpa reload halaman.
class StreamKeadaan<T> extends StatefulWidget {
  const StreamKeadaan({
    super.key,
    required this.stream,
    required this.builder,
    required this.isEmpty,
    this.streamFactory,
    this.onRetry,
    this.judulKosong = 'Belum ada data',
    this.pesanKosong = 'Data akan muncul di sini setelah ditambahkan',
    this.ikonKosong = Icons.inbox_outlined,
    this.labelAksiKosong,
    this.onAksiKosong,
    this.judulError = 'Data belum bisa dimuat',
    this.pesanError =
        'Periksa koneksi internet dan aturan keamanan Firestore, lalu coba lagi.',
    this.labelCobaLagi = 'Coba Lagi',
  });

  /// Stream awal. Dipakai bila [streamFactory] tidak diberikan.
  final Stream<T> stream;

  /// Pabrik stream. Bila diisi, dipanggil ulang setiap kali **Coba Lagi**
  /// ditekan supaya langganan Firestore benar-benar dibuka kembali.
  final Stream<T> Function()? streamFactory;
  final VoidCallback? onRetry;

  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data) isEmpty;

  final String judulKosong;
  final String pesanKosong;
  final IconData ikonKosong;
  final String? labelAksiKosong;
  final VoidCallback? onAksiKosong;

  final String judulError;
  final String pesanError;
  final String labelCobaLagi;

  @override
  State<StreamKeadaan<T>> createState() => _StreamKeadaanState<T>();
}

class _StreamKeadaanState<T> extends State<StreamKeadaan<T>> {
  int _percobaan = 0;
  late Stream<T> _streamAktif;

  @override
  void initState() {
    super.initState();
    _streamAktif = widget.streamFactory?.call() ?? widget.stream;
  }

  @override
  void didUpdateWidget(covariant StreamKeadaan<T> lama) {
    super.didUpdateWidget(lama);
    if (widget.streamFactory == null && widget.stream != lama.stream) {
      _streamAktif = widget.stream;
    }
  }

  void _cobaLagi() {
    widget.onRetry?.call();
    setState(() {
      _percobaan += 1;
      _streamAktif = widget.streamFactory?.call() ?? widget.stream;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      key: ValueKey<int>(_percobaan),
      stream: _streamAktif,
      builder: (context, snapshot) {
        // Selama menunggu snapshot pertama. Bila data lama sudah ada, tetap
        // tampilkan agar tidak berkedip saat stream diperbarui.
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return EmptyState(
            title: widget.judulError,
            message: widget.pesanError,
            icon: Icons.cloud_off,
            buttonText: widget.labelCobaLagi,
            onButtonPressed: _cobaLagi,
          );
        }
        final data = snapshot.data;
        if (data == null || widget.isEmpty(data)) {
          return EmptyState(
            title: widget.judulKosong,
            message: widget.pesanKosong,
            icon: widget.ikonKosong,
            buttonText: widget.labelAksiKosong,
            onButtonPressed: widget.onAksiKosong,
          );
        }
        return widget.builder(context, data);
      },
    );
  }
}
