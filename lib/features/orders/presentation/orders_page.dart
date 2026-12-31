import 'package:material_ui/material_ui.dart';
import 'package:sisa_layak_app/core/constants/app_colors.dart';
import 'package:sisa_layak_app/core/widgets/app_page_header.dart';
import 'package:sisa_layak_app/features/orders/domain/order_item.dart';
import 'package:sisa_layak_app/features/orders/presentation/orders_controller.dart';
import 'package:sisa_layak_app/features/orders/presentation/qr_ticket_screen.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final OrdersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = OrdersController();
    _controller.loadOrders();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openTicket(OrderItem order) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QrTicketScreen(
          order: order,
          onCancelOrder: order.status.isActive
              ? () => _controller.cancelOrder(order.id)
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const SectionPageHeader(
            title: 'Pesanan',
            subtitle: 'Pantau tiket pengambilan dan riwayat transaksi Anda.',
            showBottomBorder: false,
          ),
          const TabBar(
            labelColor: AppColors.primaryAction,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primaryAction,
            tabs: [
              Tab(text: 'Aktif'),
              Tab(text: 'Riwayat'),
            ],
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                switch (_controller.status) {
                  case OrdersStatus.loading:
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF176B56),
                      ),
                    );
                  case OrdersStatus.error:
                    return _OrdersErrorView(
                      message:
                          _controller.errorMessage ?? 'Gagal memuat pesanan.',
                      onRetry: _controller.loadOrders,
                    );
                  case OrdersStatus.empty:
                  case OrdersStatus.data:
                    return TabBarView(
                      children: [
                        _OrdersList(
                          orders: _controller.activeOrders,
                          emptyTitle: 'Belum ada pesanan aktif',
                          emptyMessage:
                              'Pesanan yang menunggu pengambilan akan tampil di sini.',
                          onRefresh: _controller.loadOrders,
                          onTapOrder: _openTicket,
                        ),
                        _OrdersList(
                          orders: _controller.historyOrders,
                          emptyTitle: 'Belum ada riwayat pesanan',
                          emptyMessage:
                              'Pesanan yang sudah selesai atau dibatalkan akan tampil di sini.',
                          onRefresh: _controller.loadOrders,
                          onTapOrder: _openTicket,
                        ),
                      ],
                    );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({
    required this.orders,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onRefresh,
    required this.onTapOrder,
  });

  final List<OrderItem> orders;
  final String emptyTitle;
  final String emptyMessage;
  final Future<void> Function() onRefresh;
  final void Function(OrderItem) onTapOrder;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        color: const Color(0xFF176B56),
        child: ListView(
          padding: const EdgeInsets.all(28),
          children: [
            const SizedBox(height: 60),
            const Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: Color(0xFF46534F),
            ),
            const SizedBox(height: 16),
            Text(
              emptyTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF1A2421),
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              emptyMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF46534F), height: 1.5),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: const Color(0xFF176B56),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          return _OrderCard(
            order: order,
            onTap: () => onTapOrder(order),
          );
        },
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final OrderItem order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final badgeBg = order.status.isActive
        ? const Color(0xFFE8F8F4)
        : const Color(0xFFF1F4F3);
    final badgeFg = order.status.isActive
        ? const Color(0xFF176B56)
        : const Color(0xFF46534F);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE2EBE8)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.storeName,
                      style: const TextStyle(
                        color: Color(0xFF1A2421),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      order.status.label,
                      style: TextStyle(
                        color: badgeFg,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${order.quantity}× ${order.bundleTitle}',
                style: const TextStyle(color: Color(0xFF46534F), fontSize: 13),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    order.formattedTotalPrice,
                    style: const TextStyle(
                      color: Color(0xFF176B56),
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  if (order.status.isActive)
                    const Row(
                      children: [
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 16,
                          color: Color(0xFF176B56),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Lihat Tiket QR',
                          style: TextStyle(
                            color: Color(0xFF176B56),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrdersErrorView extends StatelessWidget {
  const _OrdersErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 44,
              color: Color(0xFFB3261E),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF46534F), height: 1.4),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF176B56),
              ),
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
