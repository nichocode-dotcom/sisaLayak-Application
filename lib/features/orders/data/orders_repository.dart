import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

abstract class OrdersRepository {
  Future<List<OrderItem>> fetchBuyerOrders();
  Future<void> cancelOrder(String orderId);
}

class DummyOrdersRepository implements OrdersRepository {
  @override
  Future<List<OrderItem>> fetchBuyerOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      OrderItem(
        id: 'order-001',
        buyerId: 'buyer-001',
        storeId: 'store-001',
        storeName: 'Toko Roti Hangat',
        storeAddress: 'Jl. Kaliurang KM 5, Sleman',
        bundleId: 'bundle-001',
        bundleTitle: 'Paket Roti Sore Isi 4',
        quantity: 1,
        totalPrice: 18000,
        status: OrderStatus.confirmed,
        paymentMethod: 'PAY_AT_STORE',
        qrToken: 'SL-QR-982341-001',
        pickupCode: 'A7K9M2',
        expiresAt: today.add(const Duration(hours: 21, minutes: 30)),
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      OrderItem(
        id: 'order-002',
        buyerId: 'buyer-001',
        storeId: 'store-002',
        storeName: 'Warung Mbak Sari',
        storeAddress: 'Jl. Gejayan No. 14, Sleman',
        bundleId: 'bundle-002',
        bundleTitle: 'Paket Nasi dan Lauk',
        quantity: 2,
        totalPrice: 30000,
        status: OrderStatus.completed,
        paymentMethod: 'PAY_AT_STORE',
        qrToken: 'SL-QR-771204-002',
        pickupCode: 'B4P8X1',
        expiresAt: today.subtract(const Duration(days: 1, hours: 4)),
        createdAt: today.subtract(const Duration(days: 1, hours: 6)),
        verifiedAt: today.subtract(const Duration(days: 1, hours: 5)),
      ),
      OrderItem(
        id: 'order-003',
        buyerId: 'buyer-001',
        storeId: 'store-003',
        storeName: 'Kedai Kopi Senja',
        storeAddress: 'Jl. Seturan Raya No. 8, Sleman',
        bundleId: 'bundle-003',
        bundleTitle: 'Paket Minuman Sore',
        quantity: 1,
        totalPrice: 8000,
        status: OrderStatus.cancelled,
        paymentMethod: 'PAY_AT_STORE',
        qrToken: 'SL-QR-551092-003',
        pickupCode: 'C9L3Q5',
        expiresAt: today.subtract(const Duration(days: 2, hours: 3)),
        createdAt: today.subtract(const Duration(days: 2, hours: 5)),
      ),
    ];
  }

  @override
  Future<void> cancelOrder(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 450));
  }
}
