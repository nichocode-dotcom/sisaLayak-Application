enum BundleCategory {
  all('Semua'),
  bakery('Roti & Kue'),
  riceAndDishes('Nasi & Lauk'),
  beverages('Minuman'),
  traditionalSnacks('Jajanan Pasar');

  const BundleCategory(this.label);
  final String label;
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

  String get formattedDiscountedPrice => _formatRupiah(discountedPrice);
  String get formattedOriginalPrice => _formatRupiah(originalPrice);

  String get formattedDistance {
    final formatted = distanceKm.toStringAsFixed(1).replaceAll('.', ',');
    return '$formatted km';
  }

  String get formattedPickupWindow {
    return '${_formatTime(pickupStartAt)}–${_formatTime(pickupEndAt)}';
  }

  static String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour.$minute';
  }

  static String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }
}
