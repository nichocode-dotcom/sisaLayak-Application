import 'package:sisa_layak_app/core/utils/formatters.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';

/// Domain entity matching the `food_bundles` table in docs/SCHEMASQL.md.
class MerchantBundle {
  const MerchantBundle({
    required this.id,
    required this.storeId,
    required this.title,
    required this.category,
    required this.originalPrice,
    required this.discountedPrice,
    required this.stockTotal,
    required this.stockAvailable,
    required this.pickupStartAt,
    required this.pickupEndAt,
    required this.isActive,
    this.description,
    this.imageUrl,
  });

  final String id;
  final String storeId;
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

  int get soldCount {
    final sold = stockTotal - stockAvailable;
    return sold < 0 ? 0 : sold;
  }

  bool get isLowStock => isActive && stockAvailable > 0 && stockAvailable <= 2;
  bool get isOutOfStock => stockAvailable == 0;

  String get formattedOriginalPrice => Formatters.rupiah(originalPrice);
  String get formattedDiscountedPrice => Formatters.rupiah(discountedPrice);

  String get formattedPickupWindow =>
      '${Formatters.time(pickupStartAt)} - ${Formatters.time(pickupEndAt)}';

  MerchantBundle copyWith({
    String? title,
    BundleCategory? category,
    String? description,
    String? imageUrl,
    bool clearImageUrl = false,
    int? originalPrice,
    int? discountedPrice,
    int? stockTotal,
    int? stockAvailable,
    DateTime? pickupStartAt,
    DateTime? pickupEndAt,
    bool? isActive,
  }) {
    return MerchantBundle(
      id: id,
      storeId: storeId,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      imageUrl: clearImageUrl ? null : (imageUrl ?? this.imageUrl),
      originalPrice: originalPrice ?? this.originalPrice,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      stockTotal: stockTotal ?? this.stockTotal,
      stockAvailable: stockAvailable ?? this.stockAvailable,
      pickupStartAt: pickupStartAt ?? this.pickupStartAt,
      pickupEndAt: pickupEndAt ?? this.pickupEndAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

/// Payload for creating or updating a bundle via POST/PATCH /merchant/bundles.
class MerchantBundleInput {
  const MerchantBundleInput({
    required this.title,
    required this.category,
    required this.description,
    required this.originalPrice,
    required this.discountedPrice,
    required this.stockTotal,
    required this.pickupStartAt,
    required this.pickupEndAt,
    this.imageUrl,
  });

  final String title;
  final BundleCategory category;
  final String description;
  final String? imageUrl;
  final int originalPrice;
  final int discountedPrice;
  final int stockTotal;
  final DateTime pickupStartAt;
  final DateTime pickupEndAt;
}
