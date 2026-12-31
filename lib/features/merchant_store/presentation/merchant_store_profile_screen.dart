import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/auth/data/auth_repository.dart';
import 'package:sisa_layak_app/features/auth/presentation/login_screen.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_store.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';

class MerchantStoreProfileScreen extends StatefulWidget {
  const MerchantStoreProfileScreen({
    super.key,
    required this.controller,
    this.isTab = false,
  });

  final MerchantStoreController controller;
  final bool isTab;

  @override
  State<MerchantStoreProfileScreen> createState() =>
      _MerchantStoreProfileScreenState();
}

class _MerchantStoreProfileScreenState
    extends State<MerchantStoreProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;

  late TimeOfDay _closeTime;
  late bool _isOpen;
  bool _isSaving = false;
  bool _hasHydratedFromStore = false;

  static const _locationPresets = [
    (
      label: 'Jl. Kaliurang Km 5, Sleman',
      lat: -7.7621,
      lng: 110.3792,
    ),
    (
      label: 'Jl. Gejayan / Affandi, Sleman',
      lat: -7.7714,
      lng: 110.3894,
    ),
    (
      label: 'Kawasan Malioboro, Kota Yogyakarta',
      lat: -7.7926,
      lng: 110.3658,
    ),
    (
      label: 'Jl. Seturan Raya, Sleman',
      lat: -7.7689,
      lng: 110.4097,
    ),
  ];

  @override
  void initState() {
    super.initState();
    final MerchantStore? store = widget.controller.store;
    _nameController = TextEditingController(text: store?.storeName ?? '');
    _addressController = TextEditingController(text: store?.address ?? '');
    _latController = TextEditingController(
      text: store != null ? store.latitude.toStringAsFixed(4) : '-7.7621',
    );
    _lngController = TextEditingController(
      text: store != null ? store.longitude.toStringAsFixed(4) : '110.3792',
    );
    _closeTime = _parseCloseTime(store?.closeTime ?? '22:00');
    _isOpen = store?.isOpen ?? true;
    _hasHydratedFromStore = store != null;
    widget.controller.addListener(_onControllerUpdated);
  }

  void _onControllerUpdated() {
    final store = widget.controller.store;
    if (store == null) return;

    if (!_hasHydratedFromStore) {
      setState(() {
        _nameController.text = store.storeName;
        _addressController.text = store.address;
        _latController.text = store.latitude.toStringAsFixed(4);
        _lngController.text = store.longitude.toStringAsFixed(4);
        _closeTime = _parseCloseTime(store.closeTime);
        _isOpen = store.isOpen;
        _hasHydratedFromStore = true;
      });
    } else if (_isOpen != store.isOpen && !_isSaving) {
      setState(() => _isOpen = store.isOpen);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdated);
    _nameController.dispose();
    _addressController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  static TimeOfDay _parseCloseTime(String raw) {
    final parts = raw.split(':');
    final hour = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 22;
    final minute = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
    return TimeOfDay(
      hour: hour.clamp(0, 23),
      minute: minute.clamp(0, 59),
    );
  }

  String _formatCloseTimeApi(TimeOfDay value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  String _formatCloseTimeDisplay(TimeOfDay value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h.$m WIB';
  }

  Future<void> _pickCloseTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _closeTime,
      helpText: 'Pilih jam tutup gerai',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked == null) return;
    setState(() => _closeTime = picked);
  }

  void _pickPresetLocation() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih titik lokasi pratinjau',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pemilih peta interaktif (flutter_map & GPS) disambungkan pada tahap integrasi paket.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                for (final preset in _locationPresets)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primaryAction,
                    ),
                    title: Text(preset.label),
                    subtitle: Text(
                      '${preset.lat.toStringAsFixed(4)}, ${preset.lng.toStringAsFixed(4)}',
                    ),
                    onTap: () {
                      setState(() {
                        _latController.text = preset.lat.toStringAsFixed(4);
                        _lngController.text = preset.lng.toStringAsFixed(4);
                        if (_addressController.text.trim().isEmpty) {
                          _addressController.text = preset.label;
                        }
                      });
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final latitude = double.tryParse(_latController.text.trim());
    final longitude = double.tryParse(_lngController.text.trim());
    if (latitude == null || longitude == null) return;

    setState(() => _isSaving = true);
    final success = await widget.controller.saveStore(
      storeName: _nameController.text,
      address: _addressController.text,
      latitude: latitude,
      longitude: longitude,
      closeTime: _formatCloseTimeApi(_closeTime),
      isOpen: _isOpen,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      AppSnackbar.show(
        context,
        message: 'Profil gerai disimpan.',
        type: AppSnackbarType.success,
      );
      if (!widget.isTab) {
        Navigator.of(context).pop();
      }
    } else {
      AppSnackbar.show(
        context,
        message: 'Gagal menyimpan profil gerai.',
        type: AppSnackbarType.error,
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun penjual?'),
        content: const Text(
          'Anda perlu masuk kembali untuk mengelola gerai dan memvalidasi pengambilan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.statusDanger,
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await DummyAuthRepository.instance.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = DummyAuthRepository.instance.currentSession?.user;

    final formBody = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
                  const Text(
                    'Identitas & Lokasi Gerai',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Informasi ini digunakan pembeli untuk menghitung jarak dan melihat jam pengambilan.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama gerai / UMKM',
                      hintText: 'Contoh: Toko Roti Hangat',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Nama gerai wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Alamat lengkap gerai',
                      hintText: 'Nama jalan, nomor, dan kecamatan',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Alamat gerai wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _latController,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Lintang (Latitude)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < -90 || parsed > 90) {
                              return 'Koordinat lintang tidak valid.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _lngController,
                          keyboardType: const TextInputType.numberWithOptions(
                            signed: true,
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Bujur (Longitude)',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null ||
                                parsed < -180 ||
                                parsed > 180) {
                              return 'Koordinat bujur tidak valid.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: _pickPresetLocation,
                      icon: const Icon(Icons.my_location_outlined, size: 18),
                      label: const Text('Pilih titik lokasi pratinjau'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryAction,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(44, 44),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Jam tutup operasional',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _pickCloseTime,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border.all(color: AppColors.inputBorder),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.schedule_outlined,
                            color: AppColors.primaryAction,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _formatCloseTimeDisplay(_closeTime),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const Text(
                            'Ubah',
                            style: TextStyle(
                              color: AppColors.primaryAction,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      value: _isOpen,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.primaryAction,
                      title: const Text(
                        'Status gerai buka',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: const Text(
                        'Saat nonaktif, paket gerai tidak ditampilkan ke pembeli.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (value) => setState(() => _isOpen = value),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryAction,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Simpan Profil Gerai',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Divider(color: AppColors.border),
                  const SizedBox(height: 18),
                  const Text(
                    'Akun Penjual',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Penjual UMKM',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'penjual@sisalayak.id',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        if (user?.phone != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            user!.phone!,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: _confirmLogout,
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.statusDanger,
                        side: const BorderSide(color: AppColors.statusDanger),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

    if (widget.isTab) {
      return Column(
        children: [
          const SectionPageHeader(
            title: 'Profil Gerai',
            subtitle: 'Atur identitas usaha, lokasi GPS, jam tutup, dan akun.',
          ),
          Expanded(child: formBody),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Gerai'), centerTitle: false),
      body: SafeArea(child: formBody),
    );
  }
}
