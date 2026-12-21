import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  static const _titles = ['Jelajah', 'Pesanan', 'Profil'];

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _ExplorePage(),
      const _PlaceholderPage(
        icon: Icons.receipt_long_outlined,
        title: 'Pesananmu akan tampil di sini',
        message: 'Riwayat dan tiket pengambilan tersedia setelah alur pesanan dibuat.',
      ),
      const _PlaceholderPage(
        icon: Icons.person_outline,
        title: 'Profil pembeli',
        message: 'Pengaturan akun akan tersedia setelah autentikasi terhubung.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex]), centerTitle: false),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _ExplorePage extends StatefulWidget {
  const _ExplorePage();

  @override
  State<_ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<_ExplorePage> {
  final _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  static const _categories = [
    'Semua',
    'Roti & Kue',
    'Nasi & Lauk',
    'Minuman',
    'Jajanan Pasar',
  ];

  static const _bundles = [
    _BundlePreview(
      title: 'Paket Roti Sore Isi 4',
      store: 'Gerai roti contoh',
      category: 'Roti & Kue',
      distance: '1,2 km',
      discountedPrice: 'Rp18.000',
      originalPrice: 'Rp40.000',
      stockLabel: '3 paket tersisa',
      pickupTime: '19.00–21.30',
      icon: Icons.bakery_dining_outlined,
    ),
    _BundlePreview(
      title: 'Paket Nasi dan Lauk',
      store: 'Warung contoh',
      category: 'Nasi & Lauk',
      distance: '2,1 km',
      discountedPrice: 'Rp15.000',
      originalPrice: 'Rp30.000',
      stockLabel: '2 paket tersisa',
      pickupTime: '18.30–20.00',
      icon: Icons.rice_bowl_outlined,
    ),
    _BundlePreview(
      title: 'Paket Minuman Sore',
      store: 'Kedai contoh',
      category: 'Minuman',
      distance: '0,8 km',
      discountedPrice: 'Rp8.000',
      originalPrice: 'Rp14.000',
      stockLabel: '4 paket tersisa',
      pickupTime: '17.00–19.00',
      icon: Icons.local_cafe_outlined,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_BundlePreview> get _visibleBundles {
    final query = _searchQuery.trim().toLowerCase();
    return _bundles.where((bundle) {
      final matchesCategory =
          _selectedCategory == 'Semua' || bundle.category == _selectedCategory;
      final matchesSearch =
          query.isEmpty ||
          bundle.title.toLowerCase().contains(query) ||
          bundle.store.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final visibleBundles = _visibleBundles;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        const Text(
          'Makan enak,\nlebih hemat.',
          style: TextStyle(
            color: Color(0xFF1A2421),
            fontSize: 29,
            fontWeight: FontWeight.w800,
            height: 1.17,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Temukan paket makanan yang masih layak di sekitarmu.',
          style: TextStyle(color: Color(0xFF46534F), height: 1.5),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F8F4),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            children: [
              Icon(Icons.location_on_outlined, color: Color(0xFF176B56)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lokasi kamu',
                      style: TextStyle(
                        color: Color(0xFF1A2421),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Lokasi belum dipilih. Paket contoh ditampilkan untuk pratinjau.',
                      style: TextStyle(color: Color(0xFF46534F), height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onChanged: (value) => setState(() => _searchQuery = value),
          decoration: InputDecoration(
            hintText: 'Cari paket atau gerai',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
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
              borderSide: const BorderSide(color: Color(0xFF176B56), width: 2),
            ),
          ),
        ),
        const SizedBox(height: 23),
        const Text(
          'Kategori',
          style: TextStyle(
            color: Color(0xFF1A2421),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = category == _selectedCategory;
              return ChoiceChip(
                label: Text(category),
                selected: selected,
                onSelected: (_) => setState(() => _selectedCategory = category),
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
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 23),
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
            Text(
              '${visibleBundles.length} contoh',
              style: const TextStyle(
                color: Color(0xFF46534F),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Contoh data untuk pratinjau, bukan paket aktif.',
          style: TextStyle(color: Color(0xFF46534F), fontSize: 12, height: 1.4),
        ),
        const SizedBox(height: 12),
        if (visibleBundles.isEmpty)
          const _NoMatchingBundles()
        else
          for (final bundle in visibleBundles) ...[
            _BundleCard(bundle: bundle),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _BundlePreview {
  const _BundlePreview({
    required this.title,
    required this.store,
    required this.category,
    required this.distance,
    required this.discountedPrice,
    required this.originalPrice,
    required this.stockLabel,
    required this.pickupTime,
    required this.icon,
  });

  final String title;
  final String store;
  final String category;
  final String distance;
  final String discountedPrice;
  final String originalPrice;
  final String stockLabel;
  final String pickupTime;
  final IconData icon;
}

class _BundleCard extends StatelessWidget {
  const _BundleCard({required this.bundle});

  final _BundlePreview bundle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2EBE8)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 88,
            height: 108,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(bundle.icon, size: 36, color: const Color(0xFF176B56)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bundle.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF1A2421),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  bundle.store,
                  style: const TextStyle(
                    color: Color(0xFF46534F),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 7,
                  runSpacing: 5,
                  children: [
                    Text(
                      bundle.discountedPrice,
                      style: const TextStyle(
                        color: Color(0xFF176B56),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      bundle.originalPrice,
                      style: const TextStyle(
                        color: Color(0xFF46534F),
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 5,
                  children: [
                    _CardMeta(
                      icon: Icons.inventory_2_outlined,
                      label: bundle.stockLabel,
                    ),
                    _CardMeta(
                      icon: Icons.location_on_outlined,
                      label: bundle.distance,
                    ),
                    _CardMeta(
                      icon: Icons.schedule_outlined,
                      label: bundle.pickupTime,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CardMeta extends StatelessWidget {
  const _CardMeta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: const Color(0xFF46534F)),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(color: Color(0xFF46534F), fontSize: 11),
        ),
      ],
    );
  }
}

class _NoMatchingBundles extends StatelessWidget {
  const _NoMatchingBundles();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2EBE8)),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_outlined, size: 38, color: Color(0xFF46534F)),
          SizedBox(height: 12),
          Text(
            'Contoh paket tidak ditemukan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF1A2421),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Coba kata kunci atau kategori lain.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF46534F), height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: const Color(0xFF46534F)),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1A2421),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF46534F), height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
