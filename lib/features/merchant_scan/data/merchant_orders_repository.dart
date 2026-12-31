import 'package:sisa_layak_app/core/utils/formatters.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

abstract class MerchantOrdersRepository {
  Future<List<MerchantOrder>> fetchMerchantOrders();
  Future<QrVerificationResult> verifyPickupCode(String code);
}

/// In-memory preview repository replicating `verify_order_qr` rules from
/// docs/SCHEMASQL.md and docs/REST-API.md before backend integration.
class DummyMerchantOrdersRepository implements MerchantOrdersRepository {
  DummyMerchantOrdersRepository._() {
    _seedInitialData();
  }

  static final DummyMerchantOrdersRepository instance =
      DummyMerchantOrdersRepository._();

  static const String foreignStorePreviewCode = 'OTHER1';

  final List<MerchantOrder> _orders = [];

  void _seedInitialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _orders
      ..clear()
      ..addAll([
        MerchantOrder(
          id: 'd4a9b112-8871-4c22-910a-5e32f0a1b2c3',
          buyerId: 'u1a2b3c4-0000-0000-0000-000000000001',
          buyerName: 'Budi Santoso',
          storeId: 's1111111-1111-1111-1111-111111111111',
          bundleId: 'bundle-001',
          bundleTitle: 'Paket Roti Sore Isi 4',
          quantity: 1,
          totalPrice: 18000,
          status: OrderStatus.confirmed,
          paymentMethod: 'PAY_AT_STORE',
          qrToken: 'SLY-8F91D2A4E7B64C09',
          pickupCode: 'A7K9M2',
          expiresAt: now.add(const Duration(hours: 2)),
          createdAt: now.subtract(const Duration(minutes: 25)),
        ),
        MerchantOrder(
          id: 'd4a9b112-8871-4c22-910a-5e32f0a1b2c4',
          buyerId: 'u1a2b3c4-0000-0000-0000-000000000011',
          buyerName: 'Rina Kusuma',
          storeId: 's1111111-1111-1111-1111-111111111111',
          bundleId: 'bundle-002',
          bundleTitle: 'Paket Croissant & Danish Isi 3',
          quantity: 2,
          totalPrice: 44000,
          status: OrderStatus.confirmed,
          paymentMethod: 'PAY_AT_STORE',
          qrToken: 'SLY-4C12E9B7A2D05F11',
          pickupCode: 'D3N6P8',
          expiresAt: now.add(const Duration(hours: 2, minutes: 30)),
          createdAt: now.subtract(const Duration(minutes: 12)),
        ),
        MerchantOrder(
          id: 'd4a9b112-8871-4c22-910a-5e32f0a1b2c5',
          buyerId: 'u1a2b3c4-0000-0000-0000-000000000012',
          buyerName: 'Dimas Pratama',
          storeId: 's1111111-1111-1111-1111-111111111111',
          bundleId: 'bundle-001',
          bundleTitle: 'Paket Roti Sore Isi 4',
          quantity: 1,
          totalPrice: 18000,
          status: OrderStatus.completed,
          paymentMethod: 'PAY_AT_STORE',
          qrToken: 'SLY-7712049931AA4402',
          pickupCode: 'B4P8X1',
          expiresAt: today.add(const Duration(hours: 21, minutes: 30)),
          createdAt: now.subtract(const Duration(hours: 2)),
          verifiedAt: now.subtract(const Duration(minutes: 45)),
        ),
        MerchantOrder(
          id: 'd4a9b112-8871-4c22-910a-5e32f0a1b2c6',
          buyerId: 'u1a2b3c4-0000-0000-0000-000000000013',
          buyerName: 'Sari Wulandari',
          storeId: 's1111111-1111-1111-1111-111111111111',
          bundleId: 'bundle-003',
          bundleTitle: 'Paket Minuman Kopi Susu 2 Cup',
          quantity: 1,
          totalPrice: 15000,
          status: OrderStatus.cancelled,
          paymentMethod: 'PAY_AT_STORE',
          qrToken: 'SLY-5510924418BC9003',
          pickupCode: 'C9L3Q5',
          expiresAt: today.add(const Duration(hours: 20, minutes: 30)),
          createdAt: now.subtract(const Duration(hours: 3)),
        ),
        MerchantOrder(
          id: 'd4a9b112-8871-4c22-910a-5e32f0a1b2c7',
          buyerId: 'u1a2b3c4-0000-0000-0000-000000000014',
          buyerName: 'Hendra Wijaya',
          storeId: 's1111111-1111-1111-1111-111111111111',
          bundleId: 'bundle-003',
          bundleTitle: 'Paket Minuman Kopi Susu 2 Cup',
          quantity: 1,
          totalPrice: 15000,
          status: OrderStatus.expired,
          paymentMethod: 'PAY_AT_STORE',
          qrToken: 'SLY-1188002299DE7104',
          pickupCode: 'E5T2W9',
          expiresAt: now.subtract(const Duration(hours: 1)),
          createdAt: now.subtract(const Duration(hours: 4)),
        ),
      ]);
  }

  @override
  Future<List<MerchantOrder>> fetchMerchantOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 320));
    return List<MerchantOrder>.unmodifiable(_orders);
  }

  @override
  Future<QrVerificationResult> verifyPickupCode(String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      throw const QrVerificationException(
        code: QrVerificationErrorCode.badRequest,
        message: 'Masukkan kode QR atau kode pengambilan 6 karakter.',
      );
    }

    if (normalized == foreignStorePreviewCode) {
      throw const QrVerificationException(
        code: QrVerificationErrorCode.forbidden,
        message: 'Kode ini bukan milik gerai Anda.',
      );
    }

    final index = _orders.indexWhere(
      (order) =>
          order.qrToken.toUpperCase() == normalized ||
          order.pickupCode.toUpperCase() == normalized,
    );

    if (index == -1) {
      throw const QrVerificationException(
        code: QrVerificationErrorCode.notFound,
        message: 'Kode QR atau kode pengambilan tidak terdaftar.',
      );
    }

    final order = _orders[index];

    if (order.status == OrderStatus.completed) {
      final usedAt = order.verifiedAt != null
          ? Formatters.timeWib(order.verifiedAt!)
          : 'sebelumnya';
      throw QrVerificationException(
        code: QrVerificationErrorCode.conflict,
        message: 'Kode sudah pernah digunakan pada $usedAt.',
      );
    }

    if (order.status == OrderStatus.expired ||
        DateTime.now().isAfter(order.expiresAt)) {
      _orders[index] = order.copyWith(status: OrderStatus.expired);
      throw const QrVerificationException(
        code: QrVerificationErrorCode.gone,
        message: 'Pesanan sudah melewati batas waktu pengambilan.',
      );
    }

    if (order.status != OrderStatus.confirmed) {
      throw QrVerificationException(
        code: QrVerificationErrorCode.conflict,
        message:
            'Pesanan berstatus ${order.status.label} dan tidak dapat diambil.',
      );
    }

    final verifiedAt = DateTime.now();
    _orders[index] = order.copyWith(
      status: OrderStatus.completed,
      verifiedAt: verifiedAt,
    );

    return QrVerificationResult(
      orderId: order.id,
      buyerName: order.buyerName,
      bundleTitle: order.bundleTitle,
      quantity: order.quantity,
      totalPrice: order.totalPrice,
      status: OrderStatus.completed,
      verifiedAt: verifiedAt,
    );
  }

  void resetForTesting() {
    _seedInitialData();
  }
}
