import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/buyer_explore/domain/food_bundle.dart';

class BundleDetailScreen extends StatefulWidget {
  const BundleDetailScreen({super.key, required this.bundle});

  final FoodBundle bundle;

  @override
  State<BundleDetailScreen> createState() => _BundleDetailScreenState();
}

class _BundleDetailScreenState extends State<BundleDetailScreen> {
  int _quantity = 1;
  bool _isSubmitting = false;

  void _decrement() {
    if (_quantity <= 1 || _isSubmitting) return;
    setState(() => _quantity--);
  }

  void _increment() {
    if (_quantity >= widget.bundle.stockAvailable || _isSubmitting) return;
    setState(() => _quantity++);
  }

  Future<void> _handleOrder() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);

    try {
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      _showOrderResultDialog(isSuccess: true);
    } catch (_) {
      if (!mounted) return;
      _showOrderResultDialog(
        isSuccess: false,
        errorMessage: 'Gagal memproses pesanan. Periksa koneksi atau stok paket.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _showOrderResultDialog({
    required bool isSuccess,
    String? errorMessage,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: Colors.white,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedStatusBadge(isSuccess: isSuccess),
                const SizedBox(height: 16),
                Text(
                  isSuccess ? 'Pesanan Berhasil' : 'Pesanan Gagal',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1A2421),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (!isSuccess && errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF46534F),
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                if (isSuccess)
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF176B56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Mengerti',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Tutup'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              _handleOrder();
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF176B56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Coba Lagi',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _formatRupiah(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final bundle = widget.bundle;
    final totalPrice = bundle.discountedPrice * _quantity;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Paket'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F8F4),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _iconForCategory(bundle.category),
                  size: 72,
                  color: const Color(0xFF176B56),
                ),
              ),
              if (bundle.discountPercentage > 0)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF176B56),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Hemat ${bundle.discountPercentage}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F8F4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  bundle.category.label,
                  style: const TextStyle(
                    color: Color(0xFF176B56),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${bundle.stockAvailable} paket tersisa',
                style: const TextStyle(
                  color: Color(0xFF46534F),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            bundle.title,
            style: const TextStyle(
              color: Color(0xFF1A2421),
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(
                bundle.formattedDiscountedPrice,
                style: const TextStyle(
                  color: Color(0xFF176B56),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                bundle.formattedOriginalPrice,
                style: const TextStyle(
                  color: Color(0xFF46534F),
                  fontSize: 15,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE2EBE8)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      size: 20,
                      color: Color(0xFF176B56),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        bundle.storeName,
                        style: const TextStyle(
                          color: Color(0xFF1A2421),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      bundle.formattedDistance,
                      style: const TextStyle(
                        color: Color(0xFF46534F),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  bundle.storeAddress,
                  style: const TextStyle(
                    color: Color(0xFF46534F),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const Divider(height: 24, color: Color(0xFFE2EBE8)),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 18,
                      color: Color(0xFF176B56),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Ambil pukul ${bundle.formattedPickupWindow}',
                      style: const TextStyle(
                        color: Color(0xFF1A2421),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Rincian paket',
            style: TextStyle(
              color: Color(0xFF1A2421),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            bundle.description ?? 'Paket makanan layak konsumsi dari gerai.',
            style: const TextStyle(
              color: Color(0xFF46534F),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.payments_outlined, color: Color(0xFF176B56)),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pembayaran dilakukan langsung di gerai saat pengambilan.',
                    style: TextStyle(
                      color: Color(0xFF1A2421),
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFE2EBE8))),
          ),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFE2EBE8)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: _quantity > 1 ? _decrement : null,
                      icon: const Icon(Icons.remove, size: 18),
                      tooltip: 'Kurangi jumlah',
                    ),
                    Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    IconButton(
                      onPressed: _quantity < bundle.stockAvailable
                          ? _increment
                          : null,
                      icon: const Icon(Icons.add, size: 18),
                      tooltip: 'Tambah jumlah',
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: bundle.stockAvailable > 0 && !_isSubmitting
                        ? _handleOrder
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF176B56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            'Pesan • ${_formatRupiah(totalPrice)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _iconForCategory(BundleCategory category) {
    switch (category) {
      case BundleCategory.bakery:
        return Icons.bakery_dining_outlined;
      case BundleCategory.riceAndDishes:
        return Icons.rice_bowl_outlined;
      case BundleCategory.beverages:
        return Icons.local_cafe_outlined;
      case BundleCategory.traditionalSnacks:
        return Icons.cake_outlined;
      case BundleCategory.all:
        return Icons.fastfood_outlined;
    }
  }
}

class _AnimatedStatusBadge extends StatefulWidget {
  const _AnimatedStatusBadge({required this.isSuccess});

  final bool isSuccess;

  @override
  State<_AnimatedStatusBadge> createState() => _AnimatedStatusBadgeState();
}

class _AnimatedStatusBadgeState extends State<_AnimatedStatusBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _circleScale;
  late final Animation<double> _iconScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _circleScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _iconScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.30, 1.0, curve: Curves.easeOutBack),
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSuccess
        ? const Color(0xFFE8F8F4)
        : const Color(0xFFFCE8E6);
    final iconColor = widget.isSuccess
        ? const Color(0xFF176B56)
        : const Color(0xFFB3261E);
    final iconData = widget.isSuccess
        ? Icons.check_rounded
        : Icons.close_rounded;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Transform.scale(
          scale: _circleScale.value,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Transform.scale(
              scale: _iconScale.value,
              child: Icon(
                iconData,
                color: iconColor,
                size: 34,
              ),
            ),
          ),
        );
      },
    );
  }
}
