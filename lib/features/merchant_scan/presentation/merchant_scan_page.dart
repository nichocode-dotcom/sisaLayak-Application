import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/merchant_scan/data/merchant_orders_repository.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/merchant_scan_controller.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/widgets/verification_result_dialog.dart';

class MerchantScanPage extends StatefulWidget {
  const MerchantScanPage({
    super.key,
    required this.controller,
  });

  final MerchantScanController controller;

  @override
  State<MerchantScanPage> createState() => _MerchantScanPageState();
}

class _MerchantScanPageState extends State<MerchantScanPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncPrefilledCode);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncPrefilledCode);
    _codeController.dispose();
    super.dispose();
  }

  void _syncPrefilledCode() {
    final prefilled = widget.controller.prefilledCode;
    if (prefilled != null && prefilled != _codeController.text) {
      _codeController.text = prefilled;
      widget.controller.clearPrefilledCode();
    }
  }

  Future<void> _verifyRawCode(String rawCode) async {
    if (widget.controller.isVerifying) return;

    try {
      final result = await widget.controller.verifyCode(rawCode);
      if (!mounted) return;
      _codeController.clear();
      await showDialog<void>(
        context: context,
        builder: (_) => VerificationResultDialog.success(result),
      );
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Pesanan ${result.buyerName} selesai diverifikasi.',
        type: AppSnackbarType.success,
      );
    } on QrVerificationException catch (error) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (_) => VerificationResultDialog.failure(error),
      );
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.show(
        context,
        message: 'Gagal menghubungi server verifikasi. Coba lagi.',
        type: AppSnackbarType.error,
      );
    }
  }

  Future<void> _submitManualCode() async {
    if (!_formKey.currentState!.validate()) return;
    await _verifyRawCode(_codeController.text);
  }

  void _openPreviewQrSheet() {
    final pendingOrders = widget.controller.pendingOrders;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Simulasi Pindai QR (Pratinjau UI)',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pilih skenario kode QR untuk menguji respons validasi 200, 403, 404, 409, dan 410.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final order in pendingOrders)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.qr_code_2_rounded,
                        color: AppColors.primaryAction,
                      ),
                      title: Text(
                        '${order.pickupCode} (${order.buyerName})',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        'Valid (200 OK) - ${order.quantity}x ${order.bundleTitle}',
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        _verifyRawCode(order.qrToken);
                      },
                    ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.replay_outlined,
                      color: AppColors.statusWarning,
                    ),
                    title: const Text('B4P8X1 (Sudah pernah dipakai)'),
                    subtitle: const Text('Simulasi penolakan 409 CONFLICT'),
                    onTap: () {
                      Navigator.of(context).pop();
                      _verifyRawCode('B4P8X1');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.timer_off_outlined,
                      color: AppColors.statusDanger,
                    ),
                    title: const Text('E5T2W9 (Kedaluwarsa)'),
                    subtitle: const Text('Simulasi penolakan 410 GONE'),
                    onTap: () {
                      Navigator.of(context).pop();
                      _verifyRawCode('E5T2W9');
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.block_outlined,
                      color: AppColors.statusDanger,
                    ),
                    title: const Text(
                      '${DummyMerchantOrdersRepository.foreignStorePreviewCode} (Gerai lain)',
                    ),
                    subtitle: const Text('Simulasi penolakan 403 FORBIDDEN'),
                    onTap: () {
                      Navigator.of(context).pop();
                      _verifyRawCode(
                        DummyMerchantOrdersRepository.foreignStorePreviewCode,
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.search_off_outlined,
                      color: AppColors.textSecondary,
                    ),
                    title: const Text('ZZZZ99 (Tidak terdaftar)'),
                    subtitle: const Text('Simulasi penolakan 404 NOT_FOUND'),
                    onTap: () {
                      Navigator.of(context).pop();
                      _verifyRawCode('ZZZZ99');
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionPageHeader(
          title: 'Pindai QR',
          subtitle: 'Verifikasi tiket QR atau kode cadangan 6 karakter.',
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              final isVerifying = widget.controller.isVerifying;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    children: [
                      _CameraPreviewCard(
                        isVerifying: isVerifying,
                        pendingCount: widget.controller.pendingOrders.length,
                        onSimulateScan: _openPreviewQrSheet,
                      ),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'Input kode pengambilan manual',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Gunakan jalur cadangan ini jika kamera kesulitan membaca kode QR pembeli.',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _codeController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  _UpperCaseTextFormatter(),
                                  LengthLimitingTextInputFormatter(24),
                                ],
                                onFieldSubmitted: (_) => _submitManualCode(),
                                decoration: InputDecoration(
                                  labelText:
                                      'Kode pengambilan (6 karakter / QR)',
                                  hintText: 'Contoh: A7K9M2',
                                  border: const OutlineInputBorder(),
                                  suffixIcon:
                                      ValueListenableBuilder<TextEditingValue>(
                                        valueListenable: _codeController,
                                        builder: (context, value, _) {
                                          if (value.text.isEmpty) {
                                            return const SizedBox.shrink();
                                          }
                                          return IconButton(
                                            tooltip: 'Hapus kode',
                                            onPressed: _codeController.clear,
                                            icon: const Icon(Icons.close),
                                          );
                                        },
                                      ),
                                ),
                                validator: (value) {
                                  final trimmed = value?.trim() ?? '';
                                  if (trimmed.length < 6) {
                                    return 'Masukkan minimal 6 karakter kode pengambilan.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 48,
                                child: FilledButton(
                                  onPressed: isVerifying
                                      ? null
                                      : _submitManualCode,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primaryAction,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: isVerifying
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Verifikasi Kode',
                                          style: TextStyle(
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
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CameraPreviewCard extends StatelessWidget {
  const _CameraPreviewCard({
    required this.isVerifying,
    required this.pendingCount,
    required this.onSimulateScan,
  });

  final bool isVerifying;
  final int pendingCount;
  final VoidCallback onSimulateScan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Pratinjau Kamera QR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: 176,
            height: 176,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 2.5),
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withValues(alpha: 0.05),
            ),
            child: const Center(
              child: Icon(
                Icons.qr_code_scanner_rounded,
                size: 76,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Arahkan kamera ke tiket QR pembeli',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pendingCount > 0
                ? '$pendingCount pesanan menunggu pengambilan. Kamera langsung (mobile_scanner) aktif setelah integrasi paket.'
                : 'Belum ada pesanan aktif. Kamera langsung (mobile_scanner) aktif setelah integrasi paket.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton.icon(
              onPressed: isVerifying ? null : onSimulateScan,
              icon: const Icon(Icons.qr_code_2_rounded, size: 18),
              label: const Text(
                'Simulasi Pindai QR',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryAction,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
