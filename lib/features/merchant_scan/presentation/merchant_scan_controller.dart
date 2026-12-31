import 'package:flutter/foundation.dart';
import 'package:sisa_layak_app/features/merchant_scan/data/merchant_orders_repository.dart';
import 'package:sisa_layak_app/features/merchant_scan/domain/merchant_order.dart';
import 'package:sisa_layak_app/features/merchant_store/presentation/merchant_store_controller.dart';

class MerchantScanController extends ChangeNotifier {
  MerchantScanController({MerchantOrdersRepository? repository})
    : _repository = repository ?? DummyMerchantOrdersRepository.instance;

  final MerchantOrdersRepository _repository;

  MerchantLoadStatus _status = MerchantLoadStatus.loading;
  String? _errorMessage;
  List<MerchantOrder> _orders = const [];
  bool _isVerifying = false;
  String? _prefilledCode;

  MerchantLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<MerchantOrder> get orders => _orders;
  bool get isVerifying => _isVerifying;
  String? get prefilledCode => _prefilledCode;

  List<MerchantOrder> get pendingOrders =>
      _orders.where((order) => order.status.isActive).toList();

  List<MerchantOrder> get historyOrders =>
      _orders.where((order) => !order.status.isActive).toList();

  void setPrefilledCode(String? code) {
    _prefilledCode = code;
    notifyListeners();
  }

  void clearPrefilledCode() {
    if (_prefilledCode == null) return;
    _prefilledCode = null;
    notifyListeners();
  }

  Future<void> loadOrders() async {
    _status = MerchantLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchMerchantOrders();
      _orders = result;
      _status = result.isEmpty
          ? MerchantLoadStatus.empty
          : MerchantLoadStatus.data;
    } catch (_) {
      _errorMessage =
          'Gagal memuat pesanan masuk. Periksa koneksi Anda lalu coba lagi.';
      _status = MerchantLoadStatus.error;
    }
    notifyListeners();
  }

  /// Verifies a QR token or 6-character pickup code.
  /// Throws [QrVerificationException] when the backend/repository rejects the code.
  Future<QrVerificationResult> verifyCode(String code) async {
    _isVerifying = true;
    notifyListeners();

    try {
      final result = await _repository.verifyPickupCode(code);
      _orders = await _repository.fetchMerchantOrders();
      _status = _orders.isEmpty
          ? MerchantLoadStatus.empty
          : MerchantLoadStatus.data;
      _prefilledCode = null;
      return result;
    } finally {
      _isVerifying = false;
      notifyListeners();
    }
  }
}
