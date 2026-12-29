import 'package:flutter/foundation.dart';
import 'package:sisa_layak_app/features/orders/data/orders_repository.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

enum OrdersStatus { loading, data, empty, error }

class OrdersController extends ChangeNotifier {
  OrdersController({OrdersRepository? repository})
    : _repository = repository ?? DummyOrdersRepository();

  final OrdersRepository _repository;

  OrdersStatus _status = OrdersStatus.loading;
  String? _errorMessage;
  List<OrderItem> _orders = const [];

  OrdersStatus get status => _status;
  String? get errorMessage => _errorMessage;

  List<OrderItem> get activeOrders =>
      _orders.where((order) => order.status.isActive).toList();

  List<OrderItem> get historyOrders =>
      _orders.where((order) => !order.status.isActive).toList();

  Future<void> loadOrders() async {
    _status = OrdersStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchBuyerOrders();
      _orders = result;
      _status = result.isEmpty ? OrdersStatus.empty : OrdersStatus.data;
    } catch (_) {
      _errorMessage = 'Gagal memuat daftar pesanan. Coba lagi nanti.';
      _status = OrdersStatus.error;
    }
    notifyListeners();
  }

  Future<bool> cancelOrder(String orderId) async {
    try {
      await _repository.cancelOrder(orderId);
      _orders = _orders.map((order) {
        if (order.id == orderId) {
          return order.copyWith(status: OrderStatus.cancelled);
        }
        return order;
      }).toList();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
