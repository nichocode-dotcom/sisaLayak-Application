import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

class MerchantOrderCard extends StatelessWidget {
  const MerchantOrderCard({
    super.key,
    required this.order,
    this.onVerifyTap,
  });

  final MerchantOrder order;
  final VoidCallback? onVerifyTap;

  @override
  Widget build(BuildContext context) {
    final badge = _badgeForStatus(order.status);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: order.status.isActive ? AppColors.primaryAction : AppColors.border,
          width: order.status.isActive ? 1.2 : 1,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.buyerName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${order.quantity}x ${order.bundleTitle}',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badge.background,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.status.label,
                  style: TextStyle(
                    color: badge.foreground,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              _OrderMeta(
                icon: Icons.payments_outlined,
                label: 'Bayar di kasir: ${order.formattedTotalPrice}',
                emphasized: true,
              ),
              _OrderMeta(
                icon: order.status == OrderStatus.completed
                    ? Icons.verified_outlined
                    : Icons.schedule_outlined,
                label: order.status == OrderStatus.completed &&
                        order.formattedVerifiedAt != null
                    ? 'Diambil ${order.formattedVerifiedAt}'
                    : 'Batas ambil ${order.formattedDeadline}',
              ),
            ],
          ),
          if (order.status.isActive && onVerifyTap != null) ...[
            const Divider(height: 22, color: AppColors.border),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                onPressed: onVerifyTap,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text(
                  'Verifikasi Pengambilan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryAction,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static ({Color background, Color foreground}) _badgeForStatus(
    OrderStatus status,
  ) {
    switch (status) {
      case OrderStatus.confirmed:
        return (
          background: AppColors.statusWarningSoft,
          foreground: AppColors.statusWarning,
        );
      case OrderStatus.completed:
        return (
          background: AppColors.primarySoft,
          foreground: AppColors.primaryAction,
        );
      case OrderStatus.cancelled:
        return (
          background: AppColors.neutralSoft,
          foreground: AppColors.textSecondary,
        );
      case OrderStatus.expired:
        return (
          background: AppColors.statusDangerSoft,
          foreground: AppColors.statusDanger,
        );
    }
  }
}

class _OrderMeta extends StatelessWidget {
  const _OrderMeta({
    required this.icon,
    required this.label,
    this.emphasized = false,
  });

  final IconData icon;
  final String label;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 15,
          color: emphasized ? AppColors.primaryAction : AppColors.textSecondary,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              color: emphasized
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontSize: 12,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
