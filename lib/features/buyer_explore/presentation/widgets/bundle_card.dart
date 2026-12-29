import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';

class BundleCard extends StatelessWidget {
  const BundleCard({
    super.key,
    required this.bundle,
    required this.onTap,
  });

  final FoodBundle bundle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2EBE8)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    width: 92,
                    height: 112,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F8F4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _iconForCategory(bundle.category),
                      size: 36,
                      color: const Color(0xFF176B56),
                    ),
                  ),
                  if (bundle.discountPercentage > 0)
                    Positioned(
                      top: 6,
                      left: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF176B56),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '-${bundle.discountPercentage}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bundle.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF1A2421),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      bundle.storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF46534F),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          bundle.formattedDiscountedPrice,
                          style: const TextStyle(
                            color: Color(0xFF176B56),
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          bundle.formattedOriginalPrice,
                          style: const TextStyle(
                            color: Color(0xFF46534F),
                            fontSize: 12,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      children: [
                        _CardMeta(
                          icon: Icons.inventory_2_outlined,
                          label: '${bundle.stockAvailable} tersisa',
                        ),
                        _CardMeta(
                          icon: Icons.location_on_outlined,
                          label: bundle.formattedDistance,
                        ),
                        _CardMeta(
                          icon: Icons.schedule_outlined,
                          label: bundle.formattedPickupWindow,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
      case BundleCategory.all:
        return Icons.fastfood_outlined;
    }
  }
}

class _CardMeta extends StatelessWidget {
  const _CardMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF46534F)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF46534F), fontSize: 11),
        ),
      ],
    );
  }
}
