import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../widgets/app_panel.dart';
import '../../viewmodels/payment_view_model.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PaymentViewModel viewModel = context.watch<PaymentViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stripe Payment Integration'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            AppPanel(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF101726), Color(0xFF1E40AF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'CardField + PaymentSheet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    viewModel.isLiveMode
                        ? 'Live Stripe flow is enabled. You can confirm the card directly or present the payment sheet.'
                        : 'Demo mode is active until you provide Stripe keys and a backend endpoint. Transactions are still stored locally.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withValues(alpha: 0.86),
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppPanel(
              child: Column(
                children: <Widget>[
                  TextField(
                    controller: viewModel.amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '\$ ',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: viewModel.nameController,
                    decoration: const InputDecoration(
                      labelText: 'Customer name',
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: viewModel.emailController,
                    decoration: const InputDecoration(
                      labelText: 'Customer email',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFDCE4EF)),
                    ),
                    child: CardField(
                      onCardChanged: viewModel.updateCardDetails,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (viewModel.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          viewModel.errorMessage!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: const Color(0xFFB8331D),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ),
                  ElevatedButton(
                    onPressed: viewModel.isBusy
                        ? null
                        : () async {
                            final transaction = await context
                                .read<PaymentViewModel>()
                                .confirmCardPayment();
                            if (!context.mounted || transaction == null) {
                              return;
                            }
                            await _showConfirmationDialog(context, transaction);
                          },
                    child: viewModel.isBusy
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Text('Confirm Payment with CardField'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: viewModel.isBusy
                        ? null
                        : () async {
                            final transaction = await context
                                .read<PaymentViewModel>()
                                .presentPaymentSheet();
                            if (!context.mounted || transaction == null) {
                              return;
                            }
                            await _showConfirmationDialog(context, transaction);
                          },
                    child: const Text('Present Payment Sheet'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppPanel(
              color: const Color(0xFFFFF7E7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Test cards',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Successful: 4242 4242 4242 4242',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Authentication / edge-case: 4000 0025 0000 3155',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Use any future expiry date and any 3-digit CVC for Stripe test mode.',
                    style: Theme.of(context).textTheme.bodyMedium,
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
                    'Saved transactions',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  if (viewModel.transactions.isEmpty)
                    Text(
                      'No transactions yet. Complete a payment to see local history here.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: viewModel.transactions.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const Divider(height: 24),
                      itemBuilder: (BuildContext context, int index) {
                        final transaction = viewModel.transactions[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE7F7F2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.receipt_long_rounded),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    '${transaction.method} • ${transaction.status}',
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${formatCurrency(transaction.amount)} • ${transaction.customerEmail}',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    transaction.gatewayReference,
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showConfirmationDialog(
    BuildContext context,
    dynamic transaction,
  ) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Payment confirmed'),
          content: Text(
            'Status: ${transaction.status}\nAmount: ${formatCurrency(transaction.amount)}\nReference: ${transaction.gatewayReference}',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
