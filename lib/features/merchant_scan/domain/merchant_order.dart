import 'package:sisa_layak_app/core/utils/formatters.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

/// Domain entity matching `GET /merchant/orders` in docs/REST-API.md.
class MerchantOrder {
  const MerchantOrder({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.storeId,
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
  final String buyerName;
  final String storeId;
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

  String get formattedTotalPrice => Formatters.rupiah(totalPrice);
  String get formattedDeadline => Formatters.timeWib(expiresAt);

  String? get formattedVerifiedAt =>
      verifiedAt == null ? null : Formatters.timeWib(verifiedAt!);

  MerchantOrder copyWith({
    OrderStatus? status,
    DateTime? verifiedAt,
  }) {
    return MerchantOrder(
      id: id,
      buyerId: buyerId,
      buyerName: buyerName,
      storeId: storeId,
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
      verifiedAt: verifiedAt ?? this.verifiedAt,
    );
  }
}

/// Response payload matching `POST /merchant/orders/verify-qr` (200 OK).
class QrVerificationResult {
  const QrVerificationResult({
    required this.orderId,
    required this.buyerName,
    required this.bundleTitle,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.verifiedAt,
  });

  final String orderId;
  final String buyerName;
  final String bundleTitle;
  final int quantity;
  final int totalPrice;
  final OrderStatus status;
  final DateTime verifiedAt;

  String get formattedTotalPrice => Formatters.rupiah(totalPrice);
  String get formattedVerifiedAt => Formatters.timeWib(verifiedAt);
}

/// Matches error codes defined in docs/REST-API.md for QR verification.
enum QrVerificationErrorCode {
  badRequest(400, 'BAD_REQUEST', 'Kode Tidak Valid'),
  forbidden(403, 'FORBIDDEN', 'Bukan Milik Gerai'),
  notFound(404, 'NOT_FOUND', 'Kode Tidak Terdaftar'),
  conflict(409, 'CONFLICT', 'Tidak Dapat Dipakai'),
  gone(410, 'GONE', 'Pesanan Kedaluwarsa');

  const QrVerificationErrorCode(this.httpStatus, this.apiCode, this.title);

  final int httpStatus;
  final String apiCode;
  final String title;
}

class QrVerificationException implements Exception {
  const QrVerificationException({
    required this.code,
    required this.message,
  });

  final QrVerificationErrorCode code;
  final String message;

  @override
  String toString() => 'QrVerificationException(${code.apiCode}): $message';
}
