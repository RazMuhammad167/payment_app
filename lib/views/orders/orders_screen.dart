import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../viewmodels/orders_view_model.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/status_badge.dart';
import 'order_details_page.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final OrdersProvider ordersProvider = context.watch<OrdersProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Management'),
      ),
      body: RefreshIndicator(
        onRefresh: context.read<OrdersProvider>().fetchUserOrders,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: <Widget>[
            AppPanel(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF0F766E), Color(0xFF16C6A5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Tracked orders',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pull to refresh your locally saved orders, open full details, inspect delivery steps, and cancel eligible orders.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (ordersProvider.isLoading && ordersProvider.orders.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (ordersProvider.orders.isEmpty)
              AppPanel(
                child: Text(
                  'No orders yet. Complete the checkout flow to create one.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              ...ordersProvider.orders.map(
                (order) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => OrderDetailsPage(orderId: order.id),
                        ),
                      );
                    },
                    child: AppPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  'Order ${order.id.substring(0, 8).toUpperCase()}',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StatusBadge(status: order.status),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${order.items.length} items • ${formatCurrency(order.total)}',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            formatDateTime(order.createdAt),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
