import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/utils/app_snackbar.dart';
import 'package:sisa_layak_app/core/utils/formatters.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_store.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/widgets/merchant_state_views.dart';

class MerchantHomePage extends StatelessWidget {
  const MerchantHomePage({
    super.key,
    required this.controller,
    required this.onOpenStoreProfile,
    required this.onOpenCreateBundle,
    required this.onOpenBundlesTab,
    this.pendingOrdersCount,
  });

  final MerchantStoreController controller;
  final VoidCallback onOpenStoreProfile;
  final VoidCallback onOpenCreateBundle;
  final VoidCallback onOpenBundlesTab;
  final int? pendingOrdersCount;

  Future<void> _handleToggleOpen(BuildContext context, bool nextOpen) async {
    final success = await controller.toggleStoreOpen(nextOpen);
    if (!context.mounted) return;

    if (!success) {
      AppSnackbar.show(
        context,
        message: 'Gagal memperbarui status gerai.',
        type: AppSnackbarType.error,
      );
      return;
    }

    AppSnackbar.show(
      context,
      message: nextOpen ? 'Gerai dibuka kembali.' : 'Gerai ditutup sementara.',
      type: nextOpen ? AppSnackbarType.success : AppSnackbarType.warning,
      actionLabel: 'Tutup',
      onAction: () => AppSnackbar.clear(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        switch (controller.status) {
          case MerchantLoadStatus.loading:
            return Column(
              children: [
                _buildFallbackHeader(),
                const Expanded(
                  child: MerchantLoadingView(
                    label: 'Memuat ringkasan gerai...',
                  ),
                ),
              ],
            );
          case MerchantLoadStatus.error:
            return Column(
              children: [
                _buildFallbackHeader(),
                Expanded(
                  child: MerchantErrorView(
                    message:
                        controller.errorMessage ??
                        'Gagal memuat informasi gerai.',
                    onRetry: controller.loadAll,
                  ),
                ),
              ],
            );
          case MerchantLoadStatus.empty:
            return Column(
              children: [
                _buildFallbackHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: controller.loadAll,
                    color: AppColors.primaryAction,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                      children: [
                        MerchantEmptyView(
                          icon: Icons.storefront_outlined,
                          title: 'Profil gerai belum diatur',
                          message:
                              'Lengkapi nama usaha, alamat, koordinat lokasi, dan jam tutup agar pembeli di sekitar dapat menemukan paket Anda.',
                          actionLabel: 'Atur Profil Gerai',
                          onAction: onOpenStoreProfile,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          case MerchantLoadStatus.data:
            final store = controller.store;
            if (store == null) {
              return Column(
                children: [
                  _buildFallbackHeader(),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                      children: [
                        MerchantEmptyView(
                          icon: Icons.storefront_outlined,
                          title: 'Profil gerai belum diatur',
                          message:
                              'Lengkapi informasi gerai sebelum menayangkan paket makanan.',
                          actionLabel: 'Atur Profil Gerai',
                          onAction: onOpenStoreProfile,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            return _buildContent(context, store);
        }
      },
    );
  }

  Widget _buildFallbackHeader() {
    return const BrandedHeroHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Beranda Gerai',
            style: TextStyle(
              color: AppColors.headerTextPrimary,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Panel operasional gerai UMKM SisaLayak',
            style: TextStyle(
              color: AppColors.headerTextSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, MerchantStore store) {
    final summary = controller.summary;
    final activePendingCount = pendingOrdersCount ?? summary.pendingOrdersCount;
    final lowStockCount = controller.bundles
        .where((bundle) => bundle.isLowStock)
        .length;

    return RefreshIndicator(
      onRefresh: controller.loadAll,
      color: AppColors.primaryAction,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _MerchantHeroHeader(
            store: store,
            isUpdating: controller.isUpdatingStoreStatus,
            onToggleOpen: (value) => _handleToggleOpen(context, value),
            onOpenProfile: onOpenStoreProfile,
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final stackActions = constraints.maxWidth < 340;
                        final addButton = SizedBox(
                          height: 48,
                          child: FilledButton.icon(
                            onPressed: onOpenCreateBundle,
                            icon: const Icon(Icons.add, size: 20),
                            label: const Text(
                              'Tambah Paket',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primaryAction,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        );
                        final manageButton = SizedBox(
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: onOpenBundlesTab,
                            icon: const Icon(
                              Icons.inventory_2_outlined,
                              size: 18,
                            ),
                            label: const Text(
                              'Kelola Paket',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryAction,
                              side: const BorderSide(
                                color: AppColors.primaryAction,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        );

                        if (stackActions) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              addButton,
                              const SizedBox(height: 10),
                              manageButton,
                            ],
                          );
                        }
                        return Row(
                          children: [
                            Expanded(child: addButton),
                            const SizedBox(width: 12),
                            Expanded(child: manageButton),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Ringkasan hari ini',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.neutralSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Data pratinjau',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _RevenueHighlightCard(
                      todayRevenue: summary.todayRevenue,
                      completedBundlesCount: summary.completedBundlesCount,
                      pendingOrdersCount: activePendingCount,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CompactMetricCard(
                            label: 'Paket aktif',
                            value: '${controller.activeBundlesCount}',
                            detail:
                                '${controller.totalAvailableStock} porsi tersisa',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _CompactMetricCard(
                            label: 'Menunggu diambil',
                            value: '$activePendingCount',
                            detail: lowStockCount > 0
                                ? '$lowStockCount paket stok menipis'
                                : 'Stok paket terpantau aman',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Informasi gerai',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _StoreInfoTile(
                      store: store,
                      onTap: onOpenStoreProfile,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MerchantHeroHeader extends StatelessWidget {
  const _MerchantHeroHeader({
    required this.store,
    required this.isUpdating,
    required this.onToggleOpen,
    required this.onOpenProfile,
  });

  final MerchantStore store;
  final bool isUpdating;
  final ValueChanged<bool> onToggleOpen;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final isOpen = store.isOpen;
    final badgeBg = isOpen
        ? AppColors.primaryAction
        : AppColors.statusWarningSoft;
    final badgeFg = isOpen ? Colors.white : AppColors.statusWarning;

    return BrandedHeroHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Text(
                'Beranda Gerai',
                style: TextStyle(
                  color: AppColors.headerTextSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isOpen ? 'Gerai Buka' : 'Gerai Tutup',
                  style: TextStyle(
                    color: badgeFg,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.storeName,
                      style: const TextStyle(
                        color: AppColors.headerTextPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Tutup pukul ${store.formattedCloseTime} WIB',
                      style: const TextStyle(
                        color: AppColors.headerTextSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                label: 'Sakelar status buka gerai',
                toggled: isOpen,
                child: Switch(
                  value: isOpen,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryAction,
                  onChanged: isUpdating ? null : onToggleOpen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
            decoration: BoxDecoration(
              color: AppColors.headerSurface,
              border: Border.all(color: AppColors.headerBorder),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isOpen
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 17,
                      color: AppColors.primaryAction,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        isOpen
                            ? 'Paket aktif sedang tampil di katalog pembeli sekitar.'
                            : 'Gerai nonaktif sementara. Pembeli tidak melihat paket Anda.',
                        style: const TextStyle(
                          color: AppColors.headerTextSecondary,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: onOpenProfile,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primaryAction,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 6,
                      ),
                      minimumSize: const Size(44, 44),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text(
                      'Ubah profil & jam tutup',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenueHighlightCard extends StatelessWidget {
  const _RevenueHighlightCard({
    required this.todayRevenue,
    required this.completedBundlesCount,
    required this.pendingOrdersCount,
  });

  final int todayRevenue;
  final int completedBundlesCount;
  final int pendingOrdersCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Estimasi pendapatan terselamatkan',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.rupiah(todayRevenue),
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$completedBundlesCount paket terjual dari stok hari ini, $pendingOrdersCount pesanan menunggu diambil.',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactMetricCard extends StatelessWidget {
  const _CompactMetricCard({
    required this.label,
    required this.value,
    required this.detail,
  });

  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            detail,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreInfoTile extends StatelessWidget {
  const _StoreInfoTile({
    required this.store,
    required this.onTap,
  });

  final MerchantStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryAction,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.address,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Koordinat GPS: ${store.formattedCoordinates}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
