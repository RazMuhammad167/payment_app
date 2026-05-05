import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/product.dart';
import '../../viewmodels/cart_view_model.dart';
import '../../widgets/app_panel.dart';
import '../cart/address_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart & Checkout Flow'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppPanel(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFFF45D48), Color(0xFFF59E0B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Step 1 of 4 • Cart',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Add products, adjust quantities, review subtotal, tax, shipping, and apply discount codes before heading into address and payment.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.88),
                          height: 1.6,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Products',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            if (cart.isLoadingProducts)
              const Center(child: CircularProgressIndicator())
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cart.products.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 1,
                  childAspectRatio: 1.55,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (BuildContext context, int index) {
                  final Product product = cart.products[index];
                  return _ProductTile(product: product);
                },
              ),
            const SizedBox(height: 22),
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Cart items',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  if (cart.cartItems.isEmpty)
                    Text(
                      'Your cart is empty. Add something from the product list above.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cart.cartItems.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(height: 24),
                      itemBuilder: (BuildContext context, int index) {
                        final item = cart.cartItems[index];
                        return Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    item.product.title,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${formatCurrency(item.product.price)} each',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            _QuantityControl(
                              quantity: item.quantity,
                              onMinus: () => cart.decrementQuantity(item.product.id),
                              onPlus: () => cart.incrementQuantity(item.product.id),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Discount code',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cart.discountController,
                    decoration: const InputDecoration(
                      labelText: 'Try SAVE10, FLAT20, or FREESHIP',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: cart.cartItems.isEmpty ? null : cart.applyDiscountCode,
                    child: const Text('Apply discount'),
                  ),
                  if (cart.couponMessage != null) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      cart.couponMessage!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: cart.couponError
                                ? const Color(0xFFB8331D)
                                : const Color(0xFF0A7A56),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppPanel(
              child: Column(
                children: <Widget>[
                  _SummaryRow(label: 'Subtotal', value: formatCurrency(cart.subtotal)),
                  _SummaryRow(label: 'Tax (10%)', value: formatCurrency(cart.tax)),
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
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: cart.cartItems.isEmpty
                        ? null
                        : () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AddressPage(),
                              ),
                            );
                          },
                    child: const Text('Continue to Address'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.product,
  });

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      gradient: LinearGradient(
        colors: <Color>[
          colorFromHex(product.accentHex),
          colorFromHex(product.secondaryHex),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            product.category,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            product.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            product.description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  height: 1.45,
                ),
          ),
          const Spacer(),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  formatCurrency(product.price),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  minimumSize: const Size(0, 46),
                ),
                onPressed: () =>
                    context.read<CartProvider>().addToCart(product),
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityControl extends StatelessWidget {
  const _QuantityControl({
    required this.quantity,
    required this.onMinus,
    required this.onPlus,
  });

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F7FB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          IconButton(onPressed: onMinus, icon: const Icon(Icons.remove_rounded)),
          Text(
            '$quantity',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          IconButton(onPressed: onPlus, icon: const Icon(Icons.add_rounded)),
        ],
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
