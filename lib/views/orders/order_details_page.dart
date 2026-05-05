import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../viewmodels/orders_view_model.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/status_badge.dart';

class OrderDetailsPage extends StatelessWidget {
  const OrderDetailsPage({
    super.key,
    required this.orderId,
  });

  final String orderId;

  @override
  Widget build(BuildContext context) {
    final OrdersProvider ordersProvider = context.watch<OrdersProvider>();
    final OrderModel? order = ordersProvider.findById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order details')),
        body: const Center(child: Text('Order not found')),
      );
    }

    final List<OrderStatus> trackableStatuses = <OrderStatus>[
      OrderStatus.pending,
      OrderStatus.processing,
      OrderStatus.shipped,
      OrderStatus.delivered,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          children: <Widget>[
            AppPanel(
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
                  const SizedBox(height: 16),
                  if (order.status == OrderStatus.cancelled)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE8E5),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'This order has been cancelled and is no longer moving through delivery steps.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFFB8331D),
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  if (order.status == OrderStatus.cancelled)
                    const SizedBox(height: 16),
                  Text(
                    'Status stepper',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 14),
                  ...trackableStatuses.asMap().entries.map((entry) {
                    final int index = entry.key;
                    final OrderStatus status = entry.value;
                    final bool completed = order.status.progressIndex > index &&
                        order.status != OrderStatus.cancelled;
                    final bool current = order.status.progressIndex == index &&
                        order.status != OrderStatus.cancelled;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Column(
                          children: <Widget>[
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: completed || current
                                    ? const Color(0xFF16C6A5)
                                    : const Color(0xFFE4EBF3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                completed
                                    ? Icons.check_rounded
                                    : Icons.circle,
                                size: 12,
                                color: completed || current
                                    ? Colors.white
                                    : const Color(0xFF7B899F),
                              ),
                            ),
                            if (index != trackableStatuses.length - 1)
                              Container(
                                width: 2,
                                height: 44,
                                color: const Color(0xFFD8E2ED),
                              ),
                          ],
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              status.label,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight:
                                        current ? FontWeight.w800 : FontWeight.w600,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 18),
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Items', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${item.title} x${item.quantity}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ),
                          Text(
                            formatCurrency(item.lineTotal),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 28),
                  Text(
                    'Delivery address',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    order.address.fullAddress,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Payment option: ${order.paymentOption.label}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total: ${formatCurrency(order.total)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (order.transactionId != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Text(
                      'Transaction: ${order.transactionId}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: order.canCancel
                  ? () async {
                      final bool success =
                          await context.read<OrdersProvider>().cancelOrder(order);
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            success
                                ? 'Order cancelled successfully.'
                                : context.read<OrdersProvider>().errorMessage ??
                                    'Unable to cancel order.',
                          ),
                        ),
                      );
                    }
                  : null,
              child: const Text('Cancel Order'),
            ),
          ],
        ),
      ),
    );
  }
}
