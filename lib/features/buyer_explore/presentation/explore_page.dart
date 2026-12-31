import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/bundle_detail_screen.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/buyer_explore_controller.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/widgets/bundle_card.dart';
import 'package:sisa_layak_app/features/buyer_explore/presentation/widgets/explore_state_views.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.onOpenProfileTab});

  final VoidCallback? onOpenProfileTab;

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
                    color: AppColors.textPrimary,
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
                      color: AppColors.primaryAction,
                    ),
                    title: Text(location),
                    trailing: _controller.locationLabel == location
                        ? const Icon(
                            Icons.check,
                            color: AppColors.primaryAction,
                          )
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
          color: AppColors.primaryAction,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              BrandedHeroHeader(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _HeaderLocationPill(
                            label: _controller.locationLabel,
                            onTap: _handleLocationTap,
                          ),
                        ),
                        if (widget.onOpenProfileTab != null) ...[
                          const SizedBox(width: 10),
                          HeaderIconButton(
                            icon: Icons.person_outline,
                            tooltip: 'Buka profil akun',
                            onTap: widget.onOpenProfileTab!,
                            inHeroHeader: true,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Makan enak, lebih hemat.',
                      style: TextStyle(
                        color: AppColors.headerTextPrimary,
                        fontSize: 23,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Temukan paket makanan layak konsumsi di sekitarmu.',
                      style: TextStyle(
                        color: AppColors.headerTextSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onChanged: _controller.setSearchQuery,
                      decoration: InputDecoration(
                        hintText: 'Cari paket atau nama gerai',
                        hintStyle: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search,
                          color: AppColors.primaryAction,
                        ),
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
                        fillColor: AppColors.headerSurface,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.headerBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.headerBorder,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.primaryAction,
                            width: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Kategori',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 44,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: BundleCategory.values.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final BundleCategory? category = index == 0
                                  ? null
                                  : BundleCategory.values[index - 1];
                              final label = category?.label ?? 'Semua';
                              final selected =
                                  category == _controller.selectedCategory;
                              return ChoiceChip(
                                label: Text(label),
                                selected: selected,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    _controller.setCategory(category),
                                selectedColor: AppColors.primarySoft,
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.primaryAction
                                      : AppColors.inputBorder,
                                ),
                                labelStyle: TextStyle(
                                  color: selected
                                      ? AppColors.primaryAction
                                      : AppColors.textPrimary,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Expanded(
                              child: Text(
                                'Paket di sekitar',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (_controller.status == BuyerExploreStatus.data)
                              Text(
                                '${visibleBundles.length} paket',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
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
                  ),
                ),
              ),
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

class _HeaderLocationPill extends StatelessWidget {
  const _HeaderLocationPill({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.headerSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.headerBorder),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 18,
                color: AppColors.primaryAction,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Lokasi aktif',
                      style: TextStyle(
                        color: AppColors.headerTextSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.headerTextPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: AppColors.headerTextSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
