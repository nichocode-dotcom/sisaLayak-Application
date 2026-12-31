import 'package:flutter/foundation.dart';
import 'package:sisa_layak_app/features/merchant_store/data/merchant_store_repository.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_store.dart';

enum MerchantLoadStatus { loading, data, empty, error }

enum MerchantBundleFilter {
  all('Semua'),
  active('Aktif'),
  inactive('Nonaktif');

  const MerchantBundleFilter(this.label);
  final String label;
}

class MerchantStoreController extends ChangeNotifier {
  MerchantStoreController({MerchantStoreRepository? repository})
    : _repository = repository ?? DummyMerchantStoreRepository.instance;

  final MerchantStoreRepository _repository;

  MerchantLoadStatus _status = MerchantLoadStatus.loading;
  String? _errorMessage;
  MerchantStore? _store;
  List<MerchantBundle> _bundles = const [];
  MerchantDailySummary _summary = const MerchantDailySummary(
    pendingOrdersCount: 0,
    completedBundlesCount: 0,
    todayRevenue: 0,
  );
  MerchantBundleFilter _filter = MerchantBundleFilter.all;
  bool _isUpdatingStoreStatus = false;
  final Set<String> _updatingBundleIds = <String>{};

  MerchantLoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  MerchantStore? get store => _store;
  List<MerchantBundle> get bundles => _bundles;
  MerchantDailySummary get summary => _summary;
  MerchantBundleFilter get filter => _filter;
  bool get isUpdatingStoreStatus => _isUpdatingStoreStatus;

  bool isBundleUpdating(String bundleId) =>
      _updatingBundleIds.contains(bundleId);

  int get activeBundlesCount =>
      _bundles.where((bundle) => bundle.isActive && bundle.stockAvailable > 0).length;

  int get totalAvailableStock => _bundles
      .where((bundle) => bundle.isActive)
      .fold<int>(0, (sum, bundle) => sum + bundle.stockAvailable);

  List<MerchantBundle> get filteredBundles {
    switch (_filter) {
      case MerchantBundleFilter.all:
        return _bundles;
      case MerchantBundleFilter.active:
        return _bundles.where((bundle) => bundle.isActive).toList();
      case MerchantBundleFilter.inactive:
        return _bundles.where((bundle) => !bundle.isActive).toList();
    }
  }

  Future<void> loadAll() async {
    _status = MerchantLoadStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object?>([
        _repository.fetchStore(),
        _repository.fetchBundles(),
        _repository.fetchDailySummary(),
      ]);

      _store = results[0] as MerchantStore?;
      _bundles = results[1] as List<MerchantBundle>;
      _summary = results[2] as MerchantDailySummary;

      if (_store == null && _bundles.isEmpty) {
        _status = MerchantLoadStatus.empty;
      } else {
        _status = MerchantLoadStatus.data;
      }
    } catch (_) {
      _errorMessage =
          'Gagal memuat data gerai. Periksa koneksi Anda lalu coba lagi.';
      _status = MerchantLoadStatus.error;
    }
    notifyListeners();
  }

  void setFilter(MerchantBundleFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    notifyListeners();
  }

  Future<bool> toggleStoreOpen(bool isOpen) async {
    if (_isUpdatingStoreStatus || _store == null) return false;
    _isUpdatingStoreStatus = true;
    notifyListeners();

    try {
      _store = await _repository.setStoreOpen(isOpen);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isUpdatingStoreStatus = false;
      notifyListeners();
    }
  }

  Future<bool> saveStore({
    required String storeName,
    required String address,
    required double latitude,
    required double longitude,
    required String closeTime,
    required bool isOpen,
  }) async {
    try {
      _store = await _repository.saveStore(
        storeName: storeName,
        address: address,
        latitude: latitude,
        longitude: longitude,
        closeTime: closeTime,
        isOpen: isOpen,
      );
      if (_status == MerchantLoadStatus.empty) {
        _status = MerchantLoadStatus.data;
      }
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> createBundle(MerchantBundleInput input) async {
    try {
      await _repository.createBundle(input);
      await _refreshBundlesAndSummary();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateBundle({
    required String bundleId,
    required MerchantBundleInput input,
  }) async {
    try {
      await _repository.updateBundle(bundleId: bundleId, input: input);
      await _refreshBundlesAndSummary();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> adjustBundleStock(String bundleId, int delta) async {
    if (_updatingBundleIds.contains(bundleId)) return false;
    final index = _bundles.indexWhere((b) => b.id == bundleId);
    if (index == -1) return false;

    final nextStock = _bundles[index].stockAvailable + delta;
    if (nextStock < 0) return false;

    _updatingBundleIds.add(bundleId);
    notifyListeners();

    try {
      await _repository.updateBundleStock(
        bundleId: bundleId,
        stockAvailable: nextStock,
      );
      await _refreshBundlesAndSummary();
      return true;
    } catch (_) {
      return false;
    } finally {
      _updatingBundleIds.remove(bundleId);
      notifyListeners();
    }
  }

  Future<bool> toggleBundleActive(String bundleId, bool isActive) async {
    if (_updatingBundleIds.contains(bundleId)) return false;
    _updatingBundleIds.add(bundleId);
    notifyListeners();

    try {
      await _repository.setBundleActive(
        bundleId: bundleId,
        isActive: isActive,
      );
      await _refreshBundlesAndSummary();
      return true;
    } catch (_) {
      return false;
    } finally {
      _updatingBundleIds.remove(bundleId);
      notifyListeners();
    }
  }

  Future<void> _refreshBundlesAndSummary() async {
    final results = await Future.wait<Object?>([
      _repository.fetchBundles(),
      _repository.fetchDailySummary(),
    ]);
    _bundles = results[0] as List<MerchantBundle>;
    _summary = results[1] as MerchantDailySummary;
    _status = (_store == null && _bundles.isEmpty)
        ? MerchantLoadStatus.empty
        : MerchantLoadStatus.data;
    notifyListeners();
  }
}
