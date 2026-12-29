import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/bundle_detail_screen.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/buyer_explore_controller.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/widgets/bundle_card.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/widgets/explore_state_views.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/widgets/location_banner.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key});

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  late final BuyerExploreController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BuyerExploreController();
    _controller.loadBundles();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleLocationTap() {
    const locations = [
      'Sleman, Yogyakarta',
      'Kota Yogyakarta',
      'Bantul, Yogyakarta',
      'Kulon Progo, Yogyakarta',
    ];

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih lokasi sementara',
                  style: TextStyle(
                    color: Color(0xFF1A2421),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (final location in locations)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: Color(0xFF176B56),
                    ),
                    title: Text(location),
                    trailing: _controller.locationLabel == location
                        ? const Icon(Icons.check, color: Color(0xFF176B56))
                        : null,
                    onTap: () {
                      _controller.setLocationLabel(location);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleBundleTap(FoodBundle bundle) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BundleDetailScreen(bundle: bundle),
      ),
    );
  }

  void _handleResetFilters() {
    _searchController.clear();
    _controller.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final visibleBundles = _controller.visibleBundles;

        return RefreshIndicator(
          onRefresh: _controller.loadBundles,
          color: const Color(0xFF176B56),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              const Text(
                'Makan enak,\nlebih hemat.',
                style: TextStyle(
                  color: Color(0xFF1A2421),
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Temukan paket makanan yang masih layak di sekitarmu.',
                style: TextStyle(color: Color(0xFF46534F), height: 1.5),
              ),
              const SizedBox(height: 16),
              LocationBanner(
                locationLabel: _controller.locationLabel,
                onTap: _handleLocationTap,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: _controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Cari paket atau gerai',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _controller.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            _controller.setSearchQuery('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF879792)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF879792)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF176B56),
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Kategori',
                style: TextStyle(
                  color: Color(0xFF1A2421),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: BundleCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = BundleCategory.values[index];
                    final selected = category == _controller.selectedCategory;
                    return ChoiceChip(
                      label: Text(category.label),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => _controller.setCategory(category),
                      selectedColor: const Color(0xFFE8F8F4),
                      backgroundColor: Colors.white,
                      side: BorderSide(
                        color: selected
                            ? const Color(0xFF176B56)
                            : const Color(0xFF879792),
                      ),
                      labelStyle: TextStyle(
                        color: selected
                            ? const Color(0xFF176B56)
                            : const Color(0xFF1A2421),
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Expanded(
                    child: Text(
                      'Paket di sekitar',
                      style: TextStyle(
                        color: Color(0xFF1A2421),
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_controller.status == BuyerExploreStatus.data)
                    Text(
                      '${visibleBundles.length} paket',
                      style: const TextStyle(
                        color: Color(0xFF46534F),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _buildContent(visibleBundles),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContent(List<FoodBundle> visibleBundles) {
    switch (_controller.status) {
      case BuyerExploreStatus.loading:
        return const ExploreLoadingView();
      case BuyerExploreStatus.error:
        return ExploreErrorView(
          message: _controller.errorMessage ?? 'Gagal memuat data.',
          onRetry: _controller.loadBundles,
        );
      case BuyerExploreStatus.empty:
        return const ExploreEmptyView(
          title: 'Belum ada paket tersedia',
          message: 'Coba periksa kembali beberapa saat lagi.',
        );
      case BuyerExploreStatus.data:
        if (visibleBundles.isEmpty) {
          return ExploreEmptyView(
            title: 'Paket tidak ditemukan',
            message: 'Coba kata kunci atau kategori lain.',
            onResetFilters: _controller.hasActiveFilters
                ? _handleResetFilters
                : null,
          );
        }
        return Column(
          children: [
            for (var i = 0; i < visibleBundles.length; i++) ...[
              BundleCard(
                bundle: visibleBundles[i],
                onTap: () => _handleBundleTap(visibleBundles[i]),
              ),
              if (i < visibleBundles.length - 1) const SizedBox(height: 12),
            ],
          ],
        );
    }
  }
}
