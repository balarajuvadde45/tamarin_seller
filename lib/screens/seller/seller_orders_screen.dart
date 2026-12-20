import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/store_links.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../models/order.dart';
import '../../providers/seller_provider.dart';
import '../../services/api_mappers.dart';

class SellerOrdersScreen extends StatefulWidget {
  final String? orderId;

  const SellerOrdersScreen({super.key, this.orderId});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!_loading) setState(() => _loading = true);
    final error = await context.read<SellerProvider>().loadOrders();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final seller = context.watch<SellerProvider>();
    final pad = Responsive.contentPadding(context);
    final id = widget.orderId;
    final order = seller.orders.where((o) => o.id == id).firstOrNull;
    if (!_loading && _error == null && order != null) {
      return _SellerOrderDetail(order: order, refresh: _refresh);
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              context.go(id == null ? '/seller' : '/seller/orders'),
        ),
        title: Text(id == null ? 'Seller orders' : 'Order'),
        actions: [
          IconButton(
            tooltip: 'Refresh orders',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
          TextButton(
            onPressed: () => openCustomerAppStore(context),
            child: const Text('Shop'),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null || id != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_error ?? 'Order not found for this business.'),
                  TextButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _refresh,
              child: seller.orders.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 120),
                        Center(child: Text('No orders yet')),
                      ],
                    )
                  : ListView.separated(
                      padding: EdgeInsets.all(pad),
                      itemCount: seller.orders.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final o = seller.orders[i];
                        return Card(
                          child: ListTile(
                            title: Text(
                              Formatters.orderId(o.id),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${o.statusLabel}\n${o.items.map((e) => e.product.name).join(", ")}',
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              Formatters.currency(o.grandTotal),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            onTap: () => context.push('/seller/orders/${o.id}'),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}

class _SellerOrderDetail extends StatelessWidget {
  final Order order;
  final VoidCallback refresh;

  const _SellerOrderDetail({required this.order, required this.refresh});

  @override
  Widget build(BuildContext context) {
    final pad = Responsive.contentPadding(context);

    final nextActions = <(String, String)>[];
    switch (order.status) {
      case OrderStatus.placed:
        if (order.paymentMethod == 'COD' || order.paymentStatus == 'PAID') {
          nextActions.add(('CONFIRMED', 'Confirm order'));
        }
        nextActions.add(('CANCELLED', 'Cancel'));
        break;
      case OrderStatus.confirmed:
        nextActions.add(('PREPARING', 'Start preparing'));
        break;
      case OrderStatus.preparing:
        nextActions.add(('OUT_FOR_DELIVERY', 'Out for delivery'));
        break;
      case OrderStatus.outForDelivery:
        nextActions.add((
          'DELIVERED',
          order.paymentMethod == 'COD'
              ? 'Delivered and cash received'
              : 'Mark delivered',
        ));
        break;
      default:
        break;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/seller/orders'),
        ),
        title: Text(Formatters.orderId(order.id)),
        actions: [
          IconButton(
            tooltip: 'Refresh order',
            onPressed: refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(pad),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.statusLabel,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(Formatters.dateTime(order.placedAt)),
                  const SizedBox(height: 8),
                  Text(
                    '${order.address.fullAddress}, ${order.address.area}',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Items',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  ...order.items.map(
                    (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('${i.product.name} × ${i.quantity}'),
                          ),
                          Text(Formatters.currency(i.lineTotal)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        Formatters.currency(order.grandTotal),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (nextActions.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text(
              'Update status',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            const SizedBox(height: 10),
            ...nextActions.map((a) {
              final isCancel = a.$1 == 'CANCELLED';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: isCancel
                    ? OutlinedButton(
                        onPressed: () => _update(
                          context,
                          a.$1,
                          order.paymentMethod == 'COD',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(a.$2),
                      )
                    : ElevatedButton(
                        onPressed: () => _update(
                          context,
                          a.$1,
                          order.paymentMethod == 'COD',
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: Text(a.$2),
                      ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Future<void> _update(
    BuildContext context,
    String status,
    bool cashOnDelivery,
  ) async {
    if (status == 'DELIVERED') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Confirm delivery'),
          content: Text(
            cashOnDelivery
                ? 'Has the buyer received the order and paid the full cash amount?'
                : 'Has the buyer received the prepaid order?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Back'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirm'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    final seller = context.read<SellerProvider>();
    final ok = await seller.updateOrderStatus(
      order.id,
      status,
      cashCollected: status == 'DELIVERED' && cashOnDelivery,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Updated to ${orderStatusFromApi(status).name}'
              : (seller.error ?? 'Failed'),
        ),
      ),
    );
  }
}
