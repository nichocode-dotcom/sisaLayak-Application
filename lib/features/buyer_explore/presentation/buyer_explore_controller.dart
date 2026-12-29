import 'package:flutter/foundation.dart';
import 'package:sisa_layak_app/features/buyer_explore/data/buyer_explore_repository.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';

enum BuyerExploreStatus { loading, data, empty, error }

class BuyerExploreController extends ChangeNotifier {
  BuyerExploreController({BuyerExploreRepository? repository})
    : _repository = repository ?? DummyBuyerExploreRepository();

  final BuyerExploreRepository _repository;

  BuyerExploreStatus _status = BuyerExploreStatus.loading;
  String? _errorMessage;
  BundleCategory _selectedCategory = BundleCategory.all;
  String _searchQuery = '';
  String _locationLabel = 'Lokasi belum dipilih';
  List<FoodBundle> _bundles = const [];

  BuyerExploreStatus get status => _status;
  String? get errorMessage => _errorMessage;
  BundleCategory get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  String get locationLabel => _locationLabel;
  List<FoodBundle> get bundles => _bundles;

  bool get hasActiveFilters =>
      _selectedCategory != BundleCategory.all || _searchQuery.trim().isNotEmpty;

  List<FoodBundle> get visibleBundles {
    final query = _searchQuery.trim().toLowerCase();
    return _bundles.where((bundle) {
      final matchesCategory =
          _selectedCategory == BundleCategory.all ||
          bundle.category == _selectedCategory;
      final matchesSearch =
          query.isEmpty ||
          bundle.title.toLowerCase().contains(query) ||
          bundle.storeName.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  Future<void> loadBundles() async {
    _status = BuyerExploreStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _repository.fetchNearbyBundles();
      _bundles = result;
      _status = result.isEmpty
          ? BuyerExploreStatus.empty
          : BuyerExploreStatus.data;
    } catch (_) {
      _errorMessage = 'Gagal memuat paket makanan. Periksa koneksi Anda.';
      _status = BuyerExploreStatus.error;
    }
    notifyListeners();
  }

  void setCategory(BundleCategory category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategory = BundleCategory.all;
    _searchQuery = '';
    notifyListeners();
  }

  void setLocationLabel(String label) {
    if (_locationLabel == label) return;
    _locationLabel = label;
    notifyListeners();
  }
}
