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

  late double _latitude;
  late double _longitude;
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
    _latitude = store?.latitude ?? -7.7621;
    _longitude = store?.longitude ?? 110.3792;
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
        _latitude = store.latitude;
        _longitude = store.longitude;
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

  void _useCurrentLocation() {
    final current = _locationPresets.first;
    setState(() {
      _latitude = current.lat;
      _longitude = current.lng;
      if (_addressController.text.trim().isEmpty) {
        _addressController.text = current.label;
      }
    });
    AppSnackbar.show(
      context,
      message: 'Lokasi saat ini diterapkan.',
      type: AppSnackbarType.success,
    );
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
                  'Pilih lokasi gerai',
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
                        _latitude = preset.lat;
                        _longitude = preset.lng;
                        _addressController.text = preset.label;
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

    setState(() => _isSaving = true);
    final success = await widget.controller.saveStore(
      storeName: _nameController.text,
      address: _addressController.text,
      latitude: _latitude,
      longitude: _longitude,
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

  void _showAccountDetails() {
    final user = DummyAuthRepository.instance.currentSession?.user;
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Informasi Lengkap Akun',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                _AccountDetailRow(
                  label: 'Nama lengkap',
                  value: user?.fullName ?? 'Penjual UMKM',
                ),
                const Divider(height: 20, color: AppColors.border),
                const _AccountDetailRow(label: 'Peran', value: 'Penjual UMKM'),
                const Divider(height: 20, color: AppColors.border),
                _AccountDetailRow(
                  label: 'Email',
                  value: user?.email ?? 'penjual@sisalayak.id',
                ),
                const Divider(height: 20, color: AppColors.border),
                _AccountDetailRow(
                  label: 'Nomor telepon',
                  value: user?.phone ?? '-',
                ),
              ],
            ),
          ),
        );
      },
    );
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primaryAction.withValues(
                                alpha: 0.25,
                              ),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            size: 38,
                            color: AppColors.primaryAction,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user?.fullName ?? 'Penjual UMKM',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Penjual UMKM',
                            style: TextStyle(
                              color: AppColors.primaryAction,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextButton.icon(
                          onPressed: _showAccountDetails,
                          icon: const Icon(Icons.info_outline, size: 16),
                          label: const Text(
                            'Informasi lengkap',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primaryAction,
                            minimumSize: const Size(44, 40),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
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
                    'Bagian ini digunakan untuk menampilkan informasi gerai kepada pembeli.',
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
                  const SizedBox(height: 16),
                  const Text(
                    'Titik lokasi gerai',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: AppColors.primaryAction,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Titik terpasang (${_latitude.toStringAsFixed(4)}, ${_longitude.toStringAsFixed(4)})',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _useCurrentLocation,
                              icon: const Icon(
                                Icons.my_location_outlined,
                                size: 18,
                              ),
                              label: const Text('Gunakan lokasi saat ini'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primarySoft,
                                foregroundColor: AppColors.primaryAction,
                                minimumSize: const Size(44, 44),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: _pickPresetLocation,
                              icon: const Icon(Icons.map_outlined, size: 18),
                              label: const Text('Pilih lokasi sendiri'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(color: AppColors.border),
                                minimumSize: const Size(44, 44),
                              ),
                            ),
                          ],
                        ),
                      ],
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
                ],
              ),
            ),
          ),
        );

    final logoutButton = Tooltip(
      message: 'Keluar dari Akun',
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: _confirmLogout,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.logout_rounded,
              size: 20,
              color: AppColors.statusDanger,
            ),
          ),
        ),
      ),
    );

    if (widget.isTab) {
      return Column(
        children: [
          SectionPageHeader(
            title: 'Profil Gerai',
            subtitle: 'Atur akun, identitas usaha, lokasi, dan jam tutup.',
            trailing: logoutButton,
          ),
          Expanded(child: formBody),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Gerai'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(child: logoutButton),
          ),
        ],
      ),
      body: SafeArea(child: formBody),
    );
  }
}

class _AccountDetailRow extends StatelessWidget {
  const _AccountDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 116,
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
