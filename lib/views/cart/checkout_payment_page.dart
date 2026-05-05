import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/order.dart';
import '../../viewmodels/cart_view_model.dart';
import '../../widgets/app_panel.dart';
import 'order_summary_page.dart';

class CheckoutPaymentPage extends StatelessWidget {
  const CheckoutPaymentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CartProvider cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Options'),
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
                    'Step 3 of 4 • Payment',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Choose how the order should be paid. Stripe Card uses PaymentSheet when live keys are available and falls back to demo mode otherwise.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            RadioGroup<CheckoutPaymentOption>(
              groupValue: cart.selectedPaymentOption,
              onChanged: (CheckoutPaymentOption? value) {
                if (value != null) {
                  context.read<CartProvider>().setPaymentOption(value);
                }
              },
              child: Column(
                children: CheckoutPaymentOption.values
                    .map(
                      (CheckoutPaymentOption option) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AppPanel(
                          color: cart.selectedPaymentOption == option
                              ? const Color(0xFFF0F7FF)
                              : Colors.white,
                          border: Border.all(
                            color: cart.selectedPaymentOption == option
                                ? const Color(0xFF7CCBFF)
                                : const Color(0xFFDCE4EF),
                          ),
                          child: RadioListTile<CheckoutPaymentOption>(
                            contentPadding: EdgeInsets.zero,
                            value: option,
                            title: Text(option.label),
                            subtitle: Text(
                              _descriptionFor(option, cart.isLivePaymentFlow),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const OrderSummaryPage(),
                  ),
                );
              },
              child: const Text('Continue to Order Summary'),
            ),
          ],
        ),
      ),
    );
  }

  String _descriptionFor(CheckoutPaymentOption option, bool isLiveMode) {
    switch (option) {
      case CheckoutPaymentOption.stripeCard:
        return isLiveMode
            ? 'Uses live Stripe PaymentSheet at order placement.'
            : 'Uses the demo Stripe flow and still stores a payment transaction locally.';
      case CheckoutPaymentOption.wallet:
        return 'Wallet-style instant checkout for a faster saved-payment experience.';
      case CheckoutPaymentOption.cashOnDelivery:
        return 'Pay when the order arrives. The order stays pending until fulfilled.';
    }
  }
}
