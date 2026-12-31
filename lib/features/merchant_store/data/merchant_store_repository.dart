import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_bundle.dart';
import 'package:sisa_layak_app/features/merchant_store/domain/merchant_store.dart';

abstract class MerchantStoreRepository {
  Future<MerchantStore?> fetchStore();

  Future<MerchantStore> saveStore({
    required String storeName,
    required String address,
    required double latitude,
    required double longitude,
    required String closeTime,
    required bool isOpen,
  });

  Future<MerchantStore> setStoreOpen(bool isOpen);

  Future<List<MerchantBundle>> fetchBundles();

  Future<MerchantBundle> createBundle(MerchantBundleInput input);

  Future<MerchantBundle> updateBundle({
    required String bundleId,
    required MerchantBundleInput input,
  });

  Future<MerchantBundle> updateBundleStock({
    required String bundleId,
    required int stockAvailable,
  });

  Future<MerchantBundle> setBundleActive({
    required String bundleId,
    required bool isActive,
  });

  Future<MerchantDailySummary> fetchDailySummary();
}

/// In-memory preview repository before Supabase/REST integration.
class DummyMerchantStoreRepository implements MerchantStoreRepository {
  DummyMerchantStoreRepository._() {
    _seedInitialData();
  }

  static final DummyMerchantStoreRepository instance =
      DummyMerchantStoreRepository._();

  MerchantStore? _store;
  final List<MerchantBundle> _bundles = [];
  int _nextBundleNumber = 4;

  void _seedInitialData() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _store = const MerchantStore(
      id: 's1111111-1111-1111-1111-111111111111',
      ownerId: 'u1a2b3c4-0000-0000-0000-000000000002',
      storeName: 'Toko Roti Hangat',
      address: 'Jl. Kaliurang Km 5, Sleman, Yogyakarta',
      latitude: -7.7621,
      longitude: 110.3792,
      closeTime: '22:00',
      isOpen: true,
    );

    _bundles
      ..clear()
      ..addAll([
        MerchantBundle(
          id: 'bundle-001',
          storeId: _store!.id,
          title: 'Paket Roti Sore Isi 4',
          category: BundleCategory.bakery,
          description: 'Campuran roti manis dan roti tawar panggang hari ini.',
          originalPrice: 40000,
          discountedPrice: 18000,
          stockTotal: 5,
          stockAvailable: 3,
          pickupStartAt: today.add(const Duration(hours: 19)),
          pickupEndAt: today.add(const Duration(hours: 21, minutes: 30)),
          isActive: true,
        ),
        MerchantBundle(
          id: 'bundle-002',
          storeId: _store!.id,
          title: 'Paket Croissant & Danish Isi 3',
          category: BundleCategory.bakery,
          description: 'Croissant mentega dan danish kismis siap santap.',
          originalPrice: 48000,
          discountedPrice: 22000,
          stockTotal: 4,
          stockAvailable: 1,
          pickupStartAt: today.add(const Duration(hours: 19, minutes: 30)),
          pickupEndAt: today.add(const Duration(hours: 21, minutes: 45)),
          isActive: true,
        ),
        MerchantBundle(
          id: 'bundle-003',
          storeId: _store!.id,
          title: 'Paket Minuman Kopi Susu 2 Cup',
          category: BundleCategory.beverages,
          description: '2 cup kopi susu gula aren dingin kemasan tertutup.',
          originalPrice: 32000,
          discountedPrice: 15000,
          stockTotal: 3,
          stockAvailable: 0,
          pickupStartAt: today.add(const Duration(hours: 18)),
          pickupEndAt: today.add(const Duration(hours: 20, minutes: 30)),
          isActive: false,
        ),
      ]);
    _nextBundleNumber = 4;
  }

  @override
  Future<MerchantStore?> fetchStore() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return _store;
  }

  @override
  Future<MerchantStore> saveStore({
    required String storeName,
    required String address,
    required double latitude,
    required double longitude,
    required String closeTime,
    required bool isOpen,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final existing = _store;
    _store = MerchantStore(
      id: existing?.id ?? 's1111111-1111-1111-1111-111111111111',
      ownerId: existing?.ownerId ?? 'u1a2b3c4-0000-0000-0000-000000000002',
      storeName: storeName.trim(),
      address: address.trim(),
      latitude: latitude,
      longitude: longitude,
      closeTime: closeTime,
      logoUrl: existing?.logoUrl,
      isOpen: isOpen,
    );
    return _store!;
  }

  @override
  Future<MerchantStore> setStoreOpen(bool isOpen) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    if (_store == null) {
      throw StateError('Profil gerai belum diatur.');
    }
    _store = _store!.copyWith(isOpen: isOpen);
    return _store!;
  }

  @override
  Future<List<MerchantBundle>> fetchBundles() async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return List<MerchantBundle>.unmodifiable(_bundles);
  }

  @override
  Future<MerchantBundle> createBundle(MerchantBundleInput input) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final storeId = _store?.id ?? 's1111111-1111-1111-1111-111111111111';
    final bundle = MerchantBundle(
      id: 'bundle-${_nextBundleNumber.toString().padLeft(3, '0')}',
      storeId: storeId,
      title: input.title.trim(),
      category: input.category,
      description: input.description.trim().isEmpty
          ? null
          : input.description.trim(),
      imageUrl: input.imageUrl,
      originalPrice: input.originalPrice,
      discountedPrice: input.discountedPrice,
      stockTotal: input.stockTotal,
      stockAvailable: input.stockTotal,
      pickupStartAt: input.pickupStartAt,
      pickupEndAt: input.pickupEndAt,
      isActive: true,
    );
    _nextBundleNumber++;
    _bundles.insert(0, bundle);
    return bundle;
  }

  @override
  Future<MerchantBundle> updateBundle({
    required String bundleId,
    required MerchantBundleInput input,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final index = _bundles.indexWhere((b) => b.id == bundleId);
    if (index == -1) {
      throw StateError('Paket tidak ditemukan.');
    }

    final current = _bundles[index];
    final clampedAvailable = current.stockAvailable > input.stockTotal
        ? input.stockTotal
        : current.stockAvailable;

    final updated = current.copyWith(
      title: input.title.trim(),
      category: input.category,
      description: input.description.trim(),
      imageUrl: input.imageUrl,
      clearImageUrl: input.imageUrl == null,
      originalPrice: input.originalPrice,
      discountedPrice: input.discountedPrice,
      stockTotal: input.stockTotal,
      stockAvailable: clampedAvailable,
      pickupStartAt: input.pickupStartAt,
      pickupEndAt: input.pickupEndAt,
    );

    _bundles[index] = updated;
    return updated;
  }

  @override
  Future<MerchantBundle> updateBundleStock({
    required String bundleId,
    required int stockAvailable,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    final index = _bundles.indexWhere((b) => b.id == bundleId);
    if (index == -1) {
      throw StateError('Paket tidak ditemukan.');
    }

    final current = _bundles[index];
    final safeStock = stockAvailable < 0 ? 0 : stockAvailable;
    final nextTotal = safeStock > current.stockTotal
        ? safeStock
        : current.stockTotal;

    final updated = current.copyWith(
      stockTotal: nextTotal,
      stockAvailable: safeStock,
    );
    _bundles[index] = updated;
    return updated;
  }

  @override
  Future<MerchantBundle> setBundleActive({
    required String bundleId,
    required bool isActive,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final index = _bundles.indexWhere((b) => b.id == bundleId);
    if (index == -1) {
      throw StateError('Paket tidak ditemukan.');
    }

    final updated = _bundles[index].copyWith(isActive: isActive);
    _bundles[index] = updated;
    return updated;
  }

  @override
  Future<MerchantDailySummary> fetchDailySummary() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    var soldCount = 0;
    var estimatedRevenue = 0;
    for (final bundle in _bundles) {
      soldCount += bundle.soldCount;
      estimatedRevenue += bundle.soldCount * bundle.discountedPrice;
    }

    // Derived dynamically from current preview bundles (no hardcoded fake deltas).
    final pendingOrders = _bundles
        .where((bundle) => bundle.isActive && bundle.soldCount > 0)
        .length;

    return MerchantDailySummary(
      pendingOrdersCount: pendingOrders,
      completedBundlesCount: soldCount,
      todayRevenue: estimatedRevenue,
    );
  }

  void resetForTesting() {
    _seedInitialData();
  }
}
