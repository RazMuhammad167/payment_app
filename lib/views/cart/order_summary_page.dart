import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../viewmodels/cart_view_model.dart';
import '../../viewmodels/orders_view_model.dart';
import '../../widgets/app_panel.dart';
import 'checkout_confirmation_page.dart';

class OrderSummaryPage extends StatelessWidget {
  const OrderSummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Summary'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          children: <Widget>[
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Step 4 of 4 • Summary',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  ...cart.cartItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '${item.product.title} x${item.quantity}',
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
                    'Delivery',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cart.deliveryAddress?.fullAddress ?? '-',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Payment option',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    cart.selectedPaymentOption.label,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Divider(height: 28),
                  _SummaryRow(label: 'Subtotal', value: formatCurrency(cart.subtotal)),
                  _SummaryRow(label: 'Tax', value: formatCurrency(cart.tax)),
                  _SummaryRow(
                    label: 'Shipping',
                    value: cart.shippingFee == 0
                        ? 'Free'
                        : formatCurrency(cart.shippingFee),
                  ),
                  _SummaryRow(
                    label: 'Discount',
                    value: cart.discountAmount == 0
                        ? '-'
                        : '- ${formatCurrency(cart.discountAmount)}',
                  ),
                  const Divider(height: 28),
                  _SummaryRow(
                    label: 'Total',
                    value: formatCurrency(cart.total),
                    emphasize: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (cart.checkoutError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  cart.checkoutError!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: const Color(0xFFB8331D),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ElevatedButton(
              onPressed: cart.isPlacingOrder
                  ? null
                  : () async {
                      final OrderModel? order =
                          await context.read<CartProvider>().placeOrder();
                      if (!context.mounted || order == null) {
                        return;
                      }
                      context.read<OrdersProvider>().insertOrder(order);
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute<void>(
                          builder: (_) => CheckoutConfirmationPage(order: order),
                        ),
                        (Route<dynamic> route) => route.isFirst,
                      );
                    },
              child: cart.isPlacingOrder
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Text('Place Order'),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = emphasize
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
