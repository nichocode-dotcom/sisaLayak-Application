enum OrderStatus {
  confirmed('Menunggu Diambil'),
  pickedUp('Selesai'),
  cancelled('Dibatalkan'),
  expired('Kedaluwarsa');

  const OrderStatus(this.label);
  final String label;

  bool get isActive => this == OrderStatus.confirmed;
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.buyerId,
    required this.storeId,
    required this.storeName,
    required this.storeAddress,
    required this.bundleId,
    required this.bundleTitle,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.paymentMethod,
    required this.qrToken,
    required this.pickupCode,
    required this.expiresAt,
    required this.createdAt,
    this.verifiedAt,
  });

  final String id;
  final String buyerId;
  final String storeId;
  final String storeName;
  final String storeAddress;
  final String bundleId;
  final String bundleTitle;
  final int quantity;
  final int totalPrice;
  final OrderStatus status;
  final String paymentMethod;
  final String qrToken;
  final String pickupCode;
  final DateTime expiresAt;
  final DateTime createdAt;
  final DateTime? verifiedAt;

  OrderItem copyWith({OrderStatus? status}) {
    return OrderItem(
      id: id,
      buyerId: buyerId,
      storeId: storeId,
      storeName: storeName,
      storeAddress: storeAddress,
      bundleId: bundleId,
      bundleTitle: bundleTitle,
      quantity: quantity,
      totalPrice: totalPrice,
      status: status ?? this.status,
      paymentMethod: paymentMethod,
      qrToken: qrToken,
      pickupCode: pickupCode,
      expiresAt: expiresAt,
      createdAt: createdAt,
      verifiedAt: verifiedAt,
    );
  }

  String get formattedTotalPrice {
    final digits = totalPrice.toString();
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

  String get formattedDeadline {
    final hour = expiresAt.hour.toString().padLeft(2, '0');
    final minute = expiresAt.minute.toString().padLeft(2, '0');
    return '$hour.$minute WIB';
  }
}
