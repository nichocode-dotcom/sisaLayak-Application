import 'package:sisa_layak_app/core/utils/formatters.dart';

/// Matches `order_status` enum in docs/SCHEMASQL.md.
enum OrderStatus {
  confirmed('CONFIRMED', 'Menunggu Diambil'),
  completed('COMPLETED', 'Selesai'),
  cancelled('CANCELLED', 'Dibatalkan'),
  expired('EXPIRED', 'Kedaluwarsa');

  const OrderStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isActive => this == OrderStatus.confirmed;

  static OrderStatus fromApiValue(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.apiValue == value,
      orElse: () => OrderStatus.confirmed,
    );
  }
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

  String get formattedTotalPrice => Formatters.rupiah(totalPrice);
  String get formattedDeadline => Formatters.timeWib(expiresAt);
}
