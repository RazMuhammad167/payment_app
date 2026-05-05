import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/utils/app_bootstrap.dart';
import 'data/services/backend_service.dart';
import 'data/services/catalog_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/order_service.dart';
import 'data/services/payment_service.dart';
import 'data/services/review_service.dart';
import 'viewmodels/cart_view_model.dart';
import 'viewmodels/orders_view_model.dart';
import 'viewmodels/payment_view_model.dart';
import 'viewmodels/reviews_view_model.dart';
import 'views/home/home_screen.dart';

class PaymentApp extends StatelessWidget {
  const PaymentApp({
    super.key,
    required this.bootstrap,
  });

  final AppBootstrapResult bootstrap;

  @override
  Widget build(BuildContext context) {
    final LocalStorageService storage = bootstrap.storage;
    final BackendService backendService = BackendService(
      useDemoMode: bootstrap.environment.useDemoPayments,
    );
    final CatalogService catalogService = CatalogService(storage: storage);
    final PaymentService paymentService = PaymentService(
      storage: storage,
      backendService: backendService,
      useDemoPayments: bootstrap.environment.useDemoPayments,
    );
    final OrderService orderService = OrderService(
      storage: storage,
      backendService: backendService,
    );
    final ReviewService reviewService = ReviewService(storage: storage);

    return MultiProvider(
      providers: [
        Provider<AppEnvironment>.value(value: bootstrap.environment),
        Provider<LocalStorageService>.value(value: storage),
        Provider<BackendService>.value(value: backendService),
        Provider<CatalogService>.value(value: catalogService),
        Provider<PaymentService>.value(value: paymentService),
        Provider<OrderService>.value(value: orderService),
        Provider<ReviewService>.value(value: reviewService),
        ChangeNotifierProvider(
          create: (_) => PaymentViewModel(paymentService: paymentService)
            ..loadTransactions(),
        ),
        ChangeNotifierProvider(
          create: (_) => CartProvider(
            catalogService: catalogService,
            orderService: orderService,
            paymentService: paymentService,
          )..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(orderService: orderService)
            ..fetchUserOrders(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReviewsViewModel(
            catalogService: catalogService,
            reviewService: reviewService,
          )..load(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'payment_app',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
