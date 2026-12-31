import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/widgets/merchant_bundle_card.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/widgets/merchant_state_views.dart';

class MerchantBundlesPage extends StatelessWidget {
  const MerchantBundlesPage({
    super.key,
    required this.controller,
    required this.onCreateBundle,
    required this.onEditBundle,
  });

  final MerchantStoreController controller;
  final VoidCallback onCreateBundle;
  final ValueChanged<MerchantBundle> onEditBundle;

  Future<void> _handleAdjustStock(
    BuildContext context,
    MerchantBundle bundle,
    int delta,
  ) async {
    final success = await controller.adjustBundleStock(bundle.id, delta);
    if (!context.mounted || success) return;
    AppSnackbar.show(
      context,
      message: 'Gagal memperbarui stok paket.',
      type: AppSnackbarType.error,
    );
  }

  Future<void> _handleToggleActive(
    BuildContext context,
    MerchantBundle bundle,
    bool isActive,
  ) async {
    final success = await controller.toggleBundleActive(bundle.id, isActive);
    if (!context.mounted) return;
    AppSnackbar.show(
      context,
      message: success
          ? (isActive ? 'Paket diaktifkan.' : 'Paket dinonaktifkan.')
          : 'Gagal mengubah status paket.',
      type: !success
          ? AppSnackbarType.error
          : (isActive ? AppSnackbarType.success : AppSnackbarType.info),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SectionPageHeader(
          title: 'Kelola Paket',
          subtitle: 'Atur kuota stok dan status tayang paket gerai.',
        ),
        Expanded(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              switch (controller.status) {
                case MerchantLoadStatus.loading:
                  return const MerchantLoadingView(
                    label: 'Memuat daftar paket gerai...',
                  );
                case MerchantLoadStatus.error:
                  return MerchantErrorView(
                    message:
                        controller.errorMessage ?? 'Gagal memuat daftar paket.',
                    onRetry: controller.loadAll,
                  );
                case MerchantLoadStatus.empty:
                case MerchantLoadStatus.data:
                  return _buildContent(context);
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final visibleBundles = controller.filteredBundles;
    final hasAnyBundles = controller.bundles.isNotEmpty;

    return RefreshIndicator(
      onRefresh: controller.loadAll,
      color: AppColors.primaryAction,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: onCreateBundle,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(
                    'Tambah Paket Baru',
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
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Text(
                      'Daftar paket gerai',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${visibleBundles.length} paket',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final filter in MerchantBundleFilter.values)
                    ChoiceChip(
                      label: Text(filter.label),
                      selected: controller.filter == filter,
                      showCheckmark: false,
                      onSelected: (_) => controller.setFilter(filter),
                      selectedColor: AppColors.primarySoft,
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: controller.filter == filter
                            ? AppColors.primaryAction
                            : AppColors.inputBorder,
                      ),
                      labelStyle: TextStyle(
                        color: controller.filter == filter
                            ? AppColors.primaryAction
                            : AppColors.textPrimary,
                        fontWeight: controller.filter == filter
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (!hasAnyBundles)
                MerchantEmptyView(
                  icon: Icons.inventory_2_outlined,
                  title: 'Belum ada paket makanan',
                  message:
                      'Buat paket pertama untuk menjual makanan berlebih gerai Anda menjelang jam tutup.',
                  actionLabel: 'Tambah Paket Pertama',
                  onAction: onCreateBundle,
                )
              else if (visibleBundles.isEmpty)
                MerchantEmptyView(
                  icon: Icons.filter_list_off_outlined,
                  title: 'Tidak ada paket pada filter ini',
                  message:
                      'Belum ada paket dengan status ${controller.filter.label.toLowerCase()}.',
                  actionLabel: 'Tampilkan semua paket',
                  onAction: () =>
                      controller.setFilter(MerchantBundleFilter.all),
                )
              else
                Column(
                  children: [
                    for (var i = 0; i < visibleBundles.length; i++) ...[
                      MerchantBundleCard(
                        bundle: visibleBundles[i],
                        isUpdating: controller.isBundleUpdating(
                          visibleBundles[i].id,
                        ),
                        onDecrementStock: () => _handleAdjustStock(
                          context,
                          visibleBundles[i],
                          -1,
                        ),
                        onIncrementStock: () => _handleAdjustStock(
                          context,
                          visibleBundles[i],
                          1,
                        ),
                        onToggleActive: (value) => _handleToggleActive(
                          context,
                          visibleBundles[i],
                          value,
                        ),
                        onEdit: () => onEditBundle(visibleBundles[i]),
                      ),
                      if (i < visibleBundles.length - 1)
                        const SizedBox(height: 12),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
