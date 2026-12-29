import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';

class QrTicketScreen extends StatefulWidget {
  const QrTicketScreen({
    super.key,
    required this.order,
    this.onCancelOrder,
  });

  final OrderItem order;
  final Future<bool> Function()? onCancelOrder;

  @override
  State<QrTicketScreen> createState() => _QrTicketScreenState();
}

class _QrTicketScreenState extends State<QrTicketScreen> {
  bool _isCancelling = false;

  Future<void> _confirmCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Batalkan pesanan?'),
        content: const Text(
          'Stok paket akan dikembalikan ke gerai jika pesanan dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || widget.onCancelOrder == null) return;

    setState(() => _isCancelling = true);
    final success = await widget.onCancelOrder!();
    if (!mounted) return;
    setState(() => _isCancelling = false);

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dibatalkan.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membatalkan pesanan.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text('Tiket Pengambilan'), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE2EBE8)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                if (!order.status.isActive) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: order.status == OrderStatus.pickedUp
                          ? const Color(0xFFE8F8F4)
                          : const Color(0xFFFCE8E6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      order.status.label,
                      style: TextStyle(
                        color: order.status == OrderStatus.pickedUp
                            ? const Color(0xFF176B56)
                            : const Color(0xFFB3261E),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  order.storeName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF1A2421),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${order.quantity}× ${order.bundleTitle}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF46534F),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE2EBE8)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    size: 168,
                    color: Color(0xFF1A2421),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Kode Cadangan',
                  style: TextStyle(color: Color(0xFF46534F), fontSize: 12),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F8F4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    order.pickupCode,
                    style: const TextStyle(
                      color: Color(0xFF176B56),
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Membuka rute peta ke gerai...',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.directions_outlined, size: 18),
                        label: const Text('Arahkan'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Menghubungi gerai...'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.call_outlined, size: 18),
                        label: const Text('Hubungi'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F4),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_outlined,
                      size: 18,
                      color: Color(0xFF176B56),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Batas pengambilan: ${order.formattedDeadline}',
                      style: const TextStyle(
                        color: Color(0xFF1A2421),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Total bayar di gerai: ${order.formattedTotalPrice}',
                  style: const TextStyle(
                    color: Color(0xFF46534F),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          if (order.status.isActive && widget.onCancelOrder != null) ...[
            const SizedBox(height: 20),
            SizedBox(
              height: 46,
              child: OutlinedButton(
                onPressed: _isCancelling ? null : _confirmCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB3261E),
                  side: const BorderSide(color: Color(0xFFB3261E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isCancelling
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Batalkan Pesanan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
