import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/app_bootstrap.dart';
import '../../widgets/app_panel.dart';
import '../../widgets/feature_card.dart';
import '../../viewmodels/cart_view_model.dart';
import '../../viewmodels/orders_view_model.dart';
import '../../viewmodels/payment_view_model.dart';
import '../../viewmodels/reviews_view_model.dart';
import '../cart/cart_page.dart';
import '../orders/orders_screen.dart';
import '../payment/payment_screen.dart';
import '../reviews/reviews_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppEnvironment environment = context.watch<AppEnvironment>();
    final PaymentViewModel paymentViewModel = context.watch<PaymentViewModel>();
    final CartProvider cartProvider = context.watch<CartProvider>();
    final OrdersProvider ordersProvider = context.watch<OrdersProvider>();
    final ReviewsViewModel reviewsViewModel = context.watch<ReviewsViewModel>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xFFFFF8F2),
              Color(0xFFF3F7FF),
              Color(0xFFEFFBF8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AppPanel(
                  gradient: const LinearGradient(
                    colors: <Color>[Color(0xFF101726), Color(0xFF243A5B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'payment_app',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'A local-first commerce workspace with Stripe payments, multi-step checkout, order tracking, and product reviews.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.84),
                              height: 1.6,
                            ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          _StatusPill(
                            label: environment.useDemoPayments
                                ? 'Demo Payments'
                                : 'Live Stripe',
                            color: AppTheme.gold,
                          ),
                          _StatusPill(
                            label: 'Local SharedPreferences',
                            color: AppTheme.teal,
                          ),
                          _StatusPill(
                            label: environment.startupMessage,
                            color: const Color(0xFF7CCBFF),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Feature Dashboard',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Each card opens one required module and keeps the same polished flow across MVVM view models and local persistence.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool twoColumns = constraints.maxWidth > 720;
                    final double width = twoColumns
                        ? (constraints.maxWidth - 18) / 2
                        : constraints.maxWidth;

                    return Wrap(
                      spacing: 18,
                      runSpacing: 18,
                      children: <Widget>[
                        SizedBox(
                          width: width,
                          child: FeatureCard(
                            icon: Icons.credit_card_rounded,
                            title: 'Stripe Payments',
                            subtitle:
                                '${paymentViewModel.transactions.length} transactions saved locally with card flow and payment sheet support.',
                            badge: environment.useDemoPayments ? 'Demo' : 'Live',
                            colors: const <Color>[
                              Color(0xFF0F172A),
                              Color(0xFF1D4ED8),
                            ],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PaymentScreen(),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: FeatureCard(
                            icon: Icons.shopping_bag_rounded,
                            title: 'Cart & Checkout',
                            subtitle:
                                '${cartProvider.totalItemsCount} items ready with tax, shipping, coupons, address, payment option, and confirmation.',
                            badge: '4 steps',
                            colors: const <Color>[
                              Color(0xFFF45D48),
                              Color(0xFFF59E0B),
                            ],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const CartPage(),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: FeatureCard(
                            icon: Icons.local_shipping_rounded,
                            title: 'Order Management',
                            subtitle:
                                '${ordersProvider.orders.length} orders available with history, status stepper, details, cancel rules, and refresh.',
                            badge: 'Tracked',
                            colors: const <Color>[
                              Color(0xFF0F766E),
                              Color(0xFF16C6A5),
                            ],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const OrdersScreen(),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: width,
                          child: FeatureCard(
                            icon: Icons.reviews_rounded,
                            title: 'Reviews & Ratings',
                            subtitle:
                                '${reviewsViewModel.selectedProduct?.title ?? 'Products'} with filtering, sorting, star input, helpful votes, and average ratings.',
                            badge: 'Feedback',
                            colors: const <Color>[
                              Color(0xFF581C87),
                              Color(0xFFDB2777),
                            ],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const ReviewsScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
