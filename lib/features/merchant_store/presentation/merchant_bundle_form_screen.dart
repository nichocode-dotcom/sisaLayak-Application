import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/core/utils/formatters.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';

class MerchantBundleFormScreen extends StatefulWidget {
  const MerchantBundleFormScreen({
    super.key,
    required this.controller,
    this.initialBundle,
  });

  final MerchantStoreController controller;
  final MerchantBundle? initialBundle;

  @override
  State<MerchantBundleFormScreen> createState() =>
      _MerchantBundleFormScreenState();
}

class _MerchantBundleFormScreenState extends State<MerchantBundleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _originalPriceController;
  late final TextEditingController _discountedPriceController;
  late final TextEditingController _stockController;

  late BundleCategory _selectedCategory;
  late TimeOfDay _pickupStart;
  late TimeOfDay _pickupEnd;
  String? _selectedPhotoLabel;
  String? _timeError;
  bool _isSaving = false;

  bool get _isEditing => widget.initialBundle != null;

  @override
  void initState() {
    super.initState();
    final bundle = widget.initialBundle;
    _titleController = TextEditingController(text: bundle?.title ?? '');
    _descriptionController = TextEditingController(
      text: bundle?.description ?? '',
    );
    _originalPriceController = TextEditingController(
      text: bundle != null ? Formatters.thousands(bundle.originalPrice) : '',
    );
    _discountedPriceController = TextEditingController(
      text: bundle != null ? Formatters.thousands(bundle.discountedPrice) : '',
    );
    _stockController = TextEditingController(
      text: bundle != null ? '${bundle.stockTotal}' : '5',
    );
    _selectedCategory = bundle?.category ?? BundleCategory.bakery;
    _pickupStart = bundle != null
        ? TimeOfDay.fromDateTime(bundle.pickupStartAt)
        : const TimeOfDay(hour: 19, minute: 0);
    _pickupEnd = bundle != null
        ? TimeOfDay.fromDateTime(bundle.pickupEndAt)
        : const TimeOfDay(hour: 21, minute: 30);
    _selectedPhotoLabel = bundle?.imageUrl;

    _originalPriceController.addListener(_onPriceChanged);
    _discountedPriceController.addListener(_onPriceChanged);
  }

  @override
  void dispose() {
    _originalPriceController.removeListener(_onPriceChanged);
    _discountedPriceController.removeListener(_onPriceChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    _originalPriceController.dispose();
    _discountedPriceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  void _onPriceChanged() {
    setState(() {});
  }

  int _toMinutes(TimeOfDay value) => value.hour * 60 + value.minute;

  String _formatTime(TimeOfDay value) {
    final h = value.hour.toString().padLeft(2, '0');
    final m = value.minute.toString().padLeft(2, '0');
    return '$h.$m';
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _pickupStart : _pickupEnd,
      helpText: isStart ? 'Jam mulai pengambilan' : 'Batas akhir pengambilan',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _pickupStart = picked;
      } else {
        _pickupEnd = picked;
      }
      _timeError = _toMinutes(_pickupEnd) > _toMinutes(_pickupStart)
          ? null
          : 'Jam selesai harus lebih akhir daripada jam mulai.';
    });
  }

  void _selectPhotoPreview() {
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
                  'Foto paket (Pratinjau UI)',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Akses kamera dan galeri perangkat (image_picker) disambungkan saat tahap integrasi paket.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.primaryAction,
                  ),
                  title: const Text('Gunakan penanda foto kamera (pratinjau)'),
                  onTap: () {
                    setState(
                      () => _selectedPhotoLabel = 'Foto kamera (pratinjau)',
                    );
                    Navigator.of(context).pop();
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: AppColors.primaryAction,
                  ),
                  title: const Text('Gunakan penanda foto galeri (pratinjau)'),
                  onTap: () {
                    setState(
                      () => _selectedPhotoLabel = 'Foto galeri (pratinjau)',
                    );
                    Navigator.of(context).pop();
                  },
                ),
                if (_selectedPhotoLabel != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.delete_outline,
                      color: AppColors.statusDanger,
                    ),
                    title: const Text(
                      'Hapus foto',
                      style: TextStyle(color: AppColors.statusDanger),
                    ),
                    onTap: () {
                      setState(() => _selectedPhotoLabel = null);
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

    final isTimeValid = _toMinutes(_pickupEnd) > _toMinutes(_pickupStart);
    setState(() {
      _timeError = isTimeValid
          ? null
          : 'Jam selesai harus lebih akhir daripada jam mulai.';
    });

    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || !isTimeValid) return;

    final originalPrice =
        Formatters.parseCurrency(_originalPriceController.text) ?? 0;
    final discountedPrice =
        Formatters.parseCurrency(_discountedPriceController.text) ?? 0;
    final stockTotal = int.parse(_stockController.text.trim());

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pickupStartAt = today.add(
      Duration(hours: _pickupStart.hour, minutes: _pickupStart.minute),
    );
    final pickupEndAt = today.add(
      Duration(hours: _pickupEnd.hour, minutes: _pickupEnd.minute),
    );

    final input = MerchantBundleInput(
      title: _titleController.text,
      category: _selectedCategory,
      description: _descriptionController.text,
      imageUrl: _selectedPhotoLabel,
      originalPrice: originalPrice,
      discountedPrice: discountedPrice,
      stockTotal: stockTotal,
      pickupStartAt: pickupStartAt,
      pickupEndAt: pickupEndAt,
    );

    setState(() => _isSaving = true);
    final success = _isEditing
        ? await widget.controller.updateBundle(
            bundleId: widget.initialBundle!.id,
            input: input,
          )
        : await widget.controller.createBundle(input);

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      AppSnackbar.show(
        context,
        message: _isEditing
            ? 'Perubahan paket disimpan.'
            : 'Paket baru ditambahkan.',
        type: AppSnackbarType.success,
      );
      Navigator.of(context).pop();
    } else {
      AppSnackbar.show(
        context,
        message: 'Gagal menyimpan paket. Coba lagi.',
        type: AppSnackbarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final originalParsed = Formatters.parseCurrency(
      _originalPriceController.text,
    );
    final discountedParsed = Formatters.parseCurrency(
      _discountedPriceController.text,
    );
    final hasValidDiscountPreview =
        originalParsed != null &&
        discountedParsed != null &&
        originalParsed > 0 &&
        discountedParsed > 0 &&
        discountedParsed < originalParsed;
    final savingsAmount = hasValidDiscountPreview
        ? originalParsed - discountedParsed
        : 0;
    final discountPercent = hasValidDiscountPreview
        ? ((savingsAmount / originalParsed) * 100).round()
        : 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Paket' : 'Tambah Paket Baru'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                children: [
                  const Text(
                    'Foto paket makanan',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectPhotoPreview,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 96),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _selectedPhotoLabel != null
                            ? AppColors.primarySoft
                            : AppColors.surface,
                        border: Border.all(
                          color: _selectedPhotoLabel != null
                              ? AppColors.primaryAction
                              : AppColors.inputBorder,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _selectedPhotoLabel != null
                                  ? Icons.check_circle_outline
                                  : Icons.add_a_photo_outlined,
                              color: AppColors.primaryAction,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedPhotoLabel ??
                                      'Pilih foto paket (opsional di pratinjau)',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Ketuk untuk memilih penanda foto pratinjau.',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _titleController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama paket',
                      hintText: 'Contoh: Paket Roti Sore Isi 4',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Nama paket wajib diisi.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kategori',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in BundleCategory.values)
                        ChoiceChip(
                          label: Text(category.label),
                          selected: _selectedCategory == category,
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = category),
                          selectedColor: AppColors.primarySoft,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: _selectedCategory == category
                                ? AppColors.primaryAction
                                : AppColors.inputBorder,
                          ),
                          labelStyle: TextStyle(
                            color: _selectedCategory == category
                                ? AppColors.primaryAction
                                : AppColors.textPrimary,
                            fontWeight: _selectedCategory == category
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Deskripsi isi paket',
                      hintText: 'Jelaskan isi paket agar pembeli tahu isinya.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _originalPriceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [
                            ThousandsSeparatorInputFormatter(),
                          ],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Harga asli (Rp)',
                            hintText: '40.000',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final parsed = Formatters.parseCurrency(
                              value ?? '',
                            );
                            if (parsed == null || parsed <= 0) {
                              return 'Harga asli harus lebih dari 0.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _discountedPriceController,
                          keyboardType: TextInputType.number,
                          inputFormatters: const [
                            ThousandsSeparatorInputFormatter(),
                          ],
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Harga diskon (Rp)',
                            hintText: '18.000',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final discounted = Formatters.parseCurrency(
                              value ?? '',
                            );
                            if (discounted == null || discounted <= 0) {
                              return 'Harga diskon harus lebih dari 0.';
                            }
                            final original = Formatters.parseCurrency(
                              _originalPriceController.text,
                            );
                            if (original != null && discounted >= original) {
                              return 'Harus lebih murah dari harga asli.';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  if (hasValidDiscountPreview) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.local_offer_outlined,
                            size: 18,
                            color: AppColors.primaryAction,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Diskon $discountPercent% (pembeli hemat ${Formatters.rupiah(savingsAmount)}).',
                              style: const TextStyle(
                                color: AppColors.primaryAction,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'Kuota stok paket',
                      hintText: '5',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final stock = int.tryParse(value?.trim() ?? '');
                      if (stock == null || stock < 1) {
                        return 'Jumlah stok minimal 1 paket.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Rentang jam pengambilan (WIB)',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerField(
                          label: 'Jam mulai',
                          value: '${_formatTime(_pickupStart)} WIB',
                          onTap: () => _pickTime(isStart: true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _TimePickerField(
                          label: 'Jam selesai',
                          value: '${_formatTime(_pickupEnd)} WIB',
                          onTap: () => _pickTime(isStart: false),
                        ),
                      ),
                    ],
                  ),
                  if (_timeError != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _timeError!,
                      style: const TextStyle(
                        color: AppColors.statusDanger,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 26),
                  SizedBox(
                    height: 52,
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
                          : Text(
                              _isEditing
                                  ? 'Simpan Perubahan'
                                  : 'Tambah Paket',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  const _TimePickerField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.inputBorder),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_outlined,
                    size: 18,
                    color: AppColors.primaryAction,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
