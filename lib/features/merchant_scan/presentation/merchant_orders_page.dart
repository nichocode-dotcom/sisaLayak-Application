import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/merchant_scan_controller.dart';
import 'package:sisa_layak_app/features/merchant_scan/presentation/widgets/merchant_order_card.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/widgets/merchant_state_views.dart';

class MerchantOrdersPage extends StatelessWidget {
  const MerchantOrdersPage({
    super.key,
    required this.controller,
    required this.onOpenScanner,
    required this.onOpenBundlesTab,
  });

  final MerchantScanController controller;
  final VoidCallback onOpenScanner;
  final VoidCallback onOpenBundlesTab;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final pendingCount = controller.pendingOrders.length;

          return Column(
            children: [
              const SectionPageHeader(
                title: 'Pesanan Masuk',
                subtitle: 'Pantau pesanan aktif yang menunggu pengambilan.',
                showBottomBorder: false,
              ),
              TabBar(
                labelColor: AppColors.primaryAction,
                unselectedLabelColor: AppColors.textSecondary,
                indicatorColor: AppColors.primaryAction,
                tabs: [
                  Tab(
                    text: pendingCount > 0
                        ? 'Menunggu ($pendingCount)'
                        : 'Menunggu',
                  ),
                  const Tab(text: 'Riwayat'),
                ],
              ),
              Expanded(child: _buildBody()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (controller.status) {
      case MerchantLoadStatus.loading:
        return const MerchantLoadingView(
          label: 'Memuat daftar pesanan gerai...',
        );
      case MerchantLoadStatus.error:
        return MerchantErrorView(
          message:
              controller.errorMessage ?? 'Gagal memuat daftar pesanan gerai.',
          onRetry: controller.loadOrders,
        );
      case MerchantLoadStatus.empty:
      case MerchantLoadStatus.data:
        return TabBarView(
          children: [
            _MerchantOrderList(
              orders: controller.pendingOrders,
              emptyIcon: Icons.receipt_long_outlined,
              emptyTitle: 'Belum ada pesanan menunggu diambil',
              emptyMessage:
                  'Pesanan baru dari pembeli akan tampil di sini saat paket gerai aktif dipesan.',
              emptyActionLabel: 'Lihat Paket Gerai',
              onEmptyAction: onOpenBundlesTab,
              onRefresh: controller.loadOrders,
              onVerifyTap: onOpenScanner,
            ),
            _MerchantOrderList(
              orders: controller.historyOrders,
              emptyIcon: Icons.history_outlined,
              emptyTitle: 'Belum ada riwayat pesanan',
              emptyMessage:
                  'Pesanan yang sudah selesai diverifikasi, dibatalkan, atau kedaluwarsa tampil di sini.',
              onRefresh: controller.loadOrders,
            ),
          ],
        );
    }
  }
}

class _MerchantOrderList extends StatelessWidget {
  const _MerchantOrderList({
    required this.orders,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onRefresh,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.onVerifyTap,
  });

  final List<MerchantOrder> orders;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;
  final Future<void> Function() onRefresh;
  final VoidCallback? onVerifyTap;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        color: AppColors.primaryAction,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 28),
              children: [
                MerchantEmptyView(
                  icon: emptyIcon,
                  title: emptyTitle,
                  message: emptyMessage,
                  actionLabel: emptyActionLabel,
                  onAction: onEmptyAction,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: AppColors.primaryAction,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final order = orders[index];
              return MerchantOrderCard(
                order: order,
                onVerifyTap: order.status.isActive ? onVerifyTap : null,
              );
            },
          ),
        ),
      ),
    );
  }
}
