import 'package:sisa_layak_app/core/utils/formatters.dart';

/// Matches `bundle_category` enum in docs/SCHEMASQL.md.
enum BundleCategory {
  bakery('roti_kue', 'Roti & Kue'),
  riceAndDishes('nasi_lauk', 'Nasi & Lauk'),
  beverages('minuman', 'Minuman'),
  traditionalSnacks('jajanan_pasar', 'Jajanan Pasar');

  const BundleCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static BundleCategory fromApiValue(String value) {
    return BundleCategory.values.firstWhere(
      (category) => category.apiValue == value,
      orElse: () => BundleCategory.bakery,
    );
  }
}

class FoodBundle {
  const FoodBundle({
    required this.id,
    required this.storeId,
    required this.storeName,
    required this.storeAddress,
    required this.distanceKm,
    required this.title,
    required this.category,
    required this.originalPrice,
    required this.discountedPrice,
    required this.stockTotal,
    required this.stockAvailable,
    required this.pickupStartAt,
    required this.pickupEndAt,
    this.description,
    this.imageUrl,
    this.isActive = true,
  });

  final String id;
  final String storeId;
  final String storeName;
  final String storeAddress;
  final double distanceKm;
  final String title;
  final BundleCategory category;
  final String? description;
  final String? imageUrl;
  final int originalPrice;
  final int discountedPrice;
  final int stockTotal;
  final int stockAvailable;
  final DateTime pickupStartAt;
  final DateTime pickupEndAt;
  final bool isActive;

  int get discountPercentage {
    if (originalPrice <= 0) return 0;
    return (((originalPrice - discountedPrice) / originalPrice) * 100).round();
  }

  String get formattedDiscountedPrice => Formatters.rupiah(discountedPrice);
  String get formattedOriginalPrice => Formatters.rupiah(originalPrice);
  String get formattedDistance => Formatters.distanceKm(distanceKm);

  String get formattedPickupWindow {
    return '${Formatters.time(pickupStartAt)}–${Formatters.time(pickupEndAt)}';
  }
}
