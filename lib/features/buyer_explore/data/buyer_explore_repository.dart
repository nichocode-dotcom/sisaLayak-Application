import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';

abstract class BuyerExploreRepository {
  Future<List<FoodBundle>> fetchNearbyBundles();
}

class DummyBuyerExploreRepository implements BuyerExploreRepository {
  @override
  Future<List<FoodBundle>> fetchNearbyBundles() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      FoodBundle(
        id: 'bundle-001',
        storeId: 'store-001',
        storeName: 'Toko Roti Hangat',
        storeAddress: 'Jl. Kaliurang KM 5, Sleman',
        distanceKm: 1.2,
        title: 'Paket Roti Sore Isi 4',
        category: BundleCategory.bakery,
        description: 'Campuran roti manis dan tawar layak konsumsi.',
        originalPrice: 40000,
        discountedPrice: 18000,
        stockTotal: 5,
        stockAvailable: 3,
        pickupStartAt: today.add(const Duration(hours: 19)),
        pickupEndAt: today.add(const Duration(hours: 21, minutes: 30)),
      ),
      FoodBundle(
        id: 'bundle-002',
        storeId: 'store-002',
        storeName: 'Warung Mbak Sari',
        storeAddress: 'Jl. Gejayan No. 14, Sleman',
        distanceKm: 2.1,
        title: 'Paket Nasi dan Lauk',
        category: BundleCategory.riceAndDishes,
        description: 'Nasi putih dengan 2 lauk pilihan dan sayur.',
        originalPrice: 30000,
        discountedPrice: 15000,
        stockTotal: 4,
        stockAvailable: 2,
        pickupStartAt: today.add(const Duration(hours: 18, minutes: 30)),
        pickupEndAt: today.add(const Duration(hours: 20)),
      ),
      FoodBundle(
        id: 'bundle-003',
        storeId: 'store-003',
        storeName: 'Kedai Kopi Senja',
        storeAddress: 'Jl. Seturan Raya No. 8, Sleman',
        distanceKm: 0.8,
        title: 'Paket Minuman Sore',
        category: BundleCategory.beverages,
        description: '2 cup minuman segar pilihan gerai.',
        originalPrice: 16000,
        discountedPrice: 8000,
        stockTotal: 6,
        stockAvailable: 4,
        pickupStartAt: today.add(const Duration(hours: 17)),
        pickupEndAt: today.add(const Duration(hours: 19)),
      ),
      FoodBundle(
        id: 'bundle-004',
        storeId: 'store-004',
        storeName: 'Jajanan Pasar Bu Tini',
        storeAddress: 'Jl. Monjali No. 22, Sleman',
        distanceKm: 1.5,
        title: 'Paket Kue Tradisional Isi 6',
        category: BundleCategory.traditionalSnacks,
        description: 'Klepon, lemper, dan risoles segar hari ini.',
        originalPrice: 24000,
        discountedPrice: 12000,
        stockTotal: 3,
        stockAvailable: 2,
        pickupStartAt: today.add(const Duration(hours: 16, minutes: 30)),
        pickupEndAt: today.add(const Duration(hours: 18, minutes: 30)),
      ),
    ];
  }
}
