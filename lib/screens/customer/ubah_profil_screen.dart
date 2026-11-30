import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/validators.dart';
import '../../data/models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../services/layanan_firestore.dart';
import '../../widgets/common/custom_button.dart';

/// Form profil pelanggan: nama, telepon, dan alamat.
///
/// Data ditulis ke `users/{uid}` lewat lapisan layanan. Role dan email sengaja
/// tidak tersedia di form — Security Rules juga menolak perubahan keduanya.
class UbahProfilScreen extends StatefulWidget {
  const UbahProfilScreen({
    super.key,
    this.layanan,
    this.profil,
  });

  final LayananToko? layanan;
  final AppUser? profil;

  @override
  State<UbahProfilScreen> createState() => _UbahProfilScreenState();
}

class _UbahProfilScreenState extends State<UbahProfilScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _teleponController = TextEditingController();
  final _alamatController = TextEditingController();
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final dariRoute = widget.profil;
    final auth = context.read<AuthProvider>();
    final user = dariRoute ?? auth.currentUser;
    _namaController.text = user?.nama ?? '';
    _teleponController.text = user?.telepon ?? '';
    _alamatController.text = user?.alamat ?? '';
  }

  @override
  void dispose() {
    _namaController.dispose();
    _teleponController.dispose();
    _alamatController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _menyimpan = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await (widget.layanan ?? context.read<LayananToko>()).simpanProfil(
        nama: _namaController.text,
        telepon: _teleponController.text,
        alamat: _alamatController.text,
      );
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(content: Text('Profil berhasil disimpan')),
      );
      context.go('/akun');
    } catch (e) {
      if (!mounted) return;
      setState(() => _menyimpan = false);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan profil: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ubah Profil'),
        leading: IconButton(
          tooltip: 'Kembali tanpa menyimpan',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/akun'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.margin),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.person_outline, color: AppColors.primary),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Data ini dipakai sebagai penerima saat checkout.',
                        style: TextStyle(
                            fontSize: 13, color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _namaController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama lengkap',
                  prefixIcon: Icon(Icons.badge_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => Validators.required(v, fieldName: 'Nama'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _teleponController,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nomor telepon',
                  hintText: '081234567890',
                  prefixIcon: Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final teks = v?.trim() ?? '';
                  if (teks.isEmpty) return null;
                  return Validators.phone(teks);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _alamatController,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Alamat lengkap',
                  prefixIcon: Icon(Icons.home_outlined),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (v) => Validators.required(v, fieldName: 'Alamat'),
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: _menyimpan ? 'Menyimpan…' : 'Simpan Profil',
                icon: Icons.save_outlined,
                onPressed: _menyimpan ? null : _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
