import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';

class MerchantBundleCard extends StatelessWidget {
  const MerchantBundleCard({
    super.key,
    required this.bundle,
    required this.isUpdating,
    required this.onDecrementStock,
    required this.onIncrementStock,
    required this.onToggleActive,
    required this.onEdit,
  });

  final MerchantBundle bundle;
  final bool isUpdating;
  final VoidCallback onDecrementStock;
  final VoidCallback onIncrementStock;
  final ValueChanged<bool> onToggleActive;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final statusBadge = _resolveStatusBadge(bundle);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: bundle.isActive
                      ? AppColors.primarySoft
                      : AppColors.neutralSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _iconForCategory(bundle.category),
                  size: 32,
                  color: bundle.isActive
                      ? AppColors.primaryAction
                      : AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _StatusPill(
                              label: bundle.category.label,
                              background: AppColors.neutralSoft,
                              foreground: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(
                          label: statusBadge.label,
                          background: statusBadge.background,
                          foreground: statusBadge.foreground,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bundle.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 2,
                            children: [
                              Text(
                                bundle.formattedDiscountedPrice,
                                style: const TextStyle(
                                  color: AppColors.primaryAction,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                bundle.formattedOriginalPrice,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Hemat ${bundle.discountPercentage}%',
                          style: const TextStyle(
                            color: AppColors.primaryAction,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MetaItem(
                    icon: Icons.schedule_outlined,
                    label: 'Ambil ${bundle.formattedPickupWindow} WIB',
                  ),
                ),
                const SizedBox(width: 10),
                _MetaItem(
                  icon: Icons.inventory_2_outlined,
                  label: 'Kuota ${bundle.stockAvailable} / ${bundle.stockTotal}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Stok',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: !isUpdating && bundle.stockAvailable > 0
                                ? onDecrementStock
                                : null,
                            tooltip: 'Kurangi stok ${bundle.title}',
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Text(
                              '${bundle.stockAvailable}',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            onPressed: !isUpdating ? onIncrementStock : null,
                            tooltip: 'Tambah stok ${bundle.title}',
                            constraints: const BoxConstraints(
                              minWidth: 44,
                              minHeight: 44,
                            ),
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isUpdating ? null : onEdit,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Ubah'),
                    ),
                    const SizedBox(width: 8),
                    Semantics(
                      label: 'Aktifkan paket ${bundle.title}',
                      toggled: bundle.isActive,
                      child: Switch(
                        value: bundle.isActive,
                        activeThumbColor: Colors.white,
                        activeTrackColor: AppColors.primaryAction,
                        onChanged: isUpdating ? null : onToggleActive,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ({String label, Color background, Color foreground})
  _resolveStatusBadge(MerchantBundle bundle) {
    if (!bundle.isActive) {
      return (
        label: 'Nonaktif',
        background: AppColors.neutralSoft,
        foreground: AppColors.textSecondary,
      );
    }
    if (bundle.isOutOfStock) {
      return (
        label: 'Stok Habis',
        background: AppColors.statusDangerSoft,
        foreground: AppColors.statusDanger,
      );
    }
    if (bundle.isLowStock) {
      return (
        label: 'Stok Menipis',
        background: AppColors.statusWarningSoft,
        foreground: AppColors.statusWarning,
      );
    }
    return (
      label: 'Aktif',
      background: AppColors.primarySoft,
      foreground: AppColors.primaryAction,
    );
  }

  static IconData _iconForCategory(BundleCategory category) {
    switch (category) {
      case BundleCategory.bakery:
        return Icons.bakery_dining_outlined;
      case BundleCategory.riceAndDishes:
        return Icons.rice_bowl_outlined;
      case BundleCategory.beverages:
        return Icons.local_cafe_outlined;
      case BundleCategory.traditionalSnacks:
        return Icons.cake_outlined;
    }
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
