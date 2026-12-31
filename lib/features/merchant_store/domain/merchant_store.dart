/// Domain entity matching the `stores` table in docs/SCHEMASQL.md.
class MerchantStore {
  const MerchantStore({
    required this.id,
    required this.ownerId,
    required this.storeName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.closeTime,
    required this.isOpen,
    this.logoUrl,
  });

  final String id;
  final String ownerId;
  final String storeName;
  final String address;
  final double latitude;
  final double longitude;

  /// Stored in 24-hour `HH:mm` format matching `close_time` in REST-API.md.
  final String closeTime;
  final String? logoUrl;
  final bool isOpen;

  String get formattedCloseTime => closeTime.replaceAll(':', '.');

  String get formattedCoordinates =>
      '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';

  MerchantStore copyWith({
    String? storeName,
    String? address,
    double? latitude,
    double? longitude,
    String? closeTime,
    String? logoUrl,
    bool? isOpen,
  }) {
    return MerchantStore(
      id: id,
      ownerId: ownerId,
      storeName: storeName ?? this.storeName,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      closeTime: closeTime ?? this.closeTime,
      logoUrl: logoUrl ?? this.logoUrl,
      isOpen: isOpen ?? this.isOpen,
    );
  }
}

/// Summary values shown on the merchant home screen.
class MerchantDailySummary {
  const MerchantDailySummary({
    required this.pendingOrdersCount,
    required this.completedBundlesCount,
    required this.todayRevenue,
  });

  final int pendingOrdersCount;
  final int completedBundlesCount;
  final int todayRevenue;
}
