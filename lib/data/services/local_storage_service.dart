import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/order.dart';
import '../models/payment_transaction.dart';
import '../models/product.dart';
import '../models/review.dart';

class LocalStorageService {
  LocalStorageService({
    required SharedPreferences prefs,
  }) : _prefs = prefs;

  final SharedPreferences _prefs;

  static const String _productsKey = 'payment_app_products';
  static const String _transactionsKey = 'payment_app_transactions';
  static const String _ordersKey = 'payment_app_orders';
  static const String _reviewsKey = 'payment_app_reviews';

  Future<void> seedProducts(List<Product> products) async {
    if (_prefs.getString(_productsKey)?.isNotEmpty ?? false) {
      return;
    }
    await _prefs.setString(
      _productsKey,
      jsonEncode(
        products.map((Product product) => product.toMap()).toList(),
      ),
    );
  }

  Future<List<Product>> loadProducts({
    required List<Product> fallbackProducts,
  }) async {
    await seedProducts(fallbackProducts);
    try {
      final String? raw = _prefs.getString(_productsKey);
      if (raw == null || raw.isEmpty) {
        return fallbackProducts;
      }
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (dynamic item) =>
                Product.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      return fallbackProducts;
    }
  }

  Future<List<PaymentTransaction>> loadTransactions() async {
    try {
      final String? raw = _prefs.getString(_transactionsKey);
      if (raw == null || raw.isEmpty) {
        return <PaymentTransaction>[];
      }
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      final List<PaymentTransaction> items = decoded
          .map(
            (dynamic item) => PaymentTransaction.fromMap(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
      items.sort(
        (PaymentTransaction a, PaymentTransaction b) =>
            b.createdAt.compareTo(a.createdAt),
      );
      return items;
    } catch (_) {
      return <PaymentTransaction>[];
    }
  }

  Future<void> saveTransaction(PaymentTransaction transaction) async {
    final List<PaymentTransaction> items = await loadTransactions();
    items.removeWhere((PaymentTransaction item) => item.id == transaction.id);
    items.insert(0, transaction);
    await _prefs.setString(
      _transactionsKey,
      jsonEncode(
        items.map((PaymentTransaction item) => item.toMap()).toList(),
      ),
    );
  }

  Future<List<OrderModel>> loadOrders() async {
    try {
      final String? raw = _prefs.getString(_ordersKey);
      if (raw == null || raw.isEmpty) {
        return <OrderModel>[];
      }
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      final List<OrderModel> items = decoded
          .map(
            (dynamic item) =>
                OrderModel.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
      items.sort(
        (OrderModel a, OrderModel b) => b.createdAt.compareTo(a.createdAt),
      );
      return items;
    } catch (_) {
      return <OrderModel>[];
    }
  }

  Future<void> saveOrder(OrderModel order) async {
    final List<OrderModel> items = await loadOrders();
    items.removeWhere((OrderModel item) => item.id == order.id);
    items.insert(0, order);
    await _prefs.setString(
      _ordersKey,
      jsonEncode(items.map((OrderModel item) => item.toMap()).toList()),
    );
  }

  Future<List<ReviewModel>> loadReviews(String productId) async {
    try {
      final Map<String, List<ReviewModel>> groups = _readReviewGroups();
      final List<ReviewModel> items =
          List<ReviewModel>.from(groups[productId] ?? <ReviewModel>[]);
      items.sort(
        (ReviewModel a, ReviewModel b) => b.createdAt.compareTo(a.createdAt),
      );
      return items;
    } catch (_) {
      return <ReviewModel>[];
    }
  }

  Future<void> saveReview(ReviewModel review) async {
    final Map<String, List<ReviewModel>> groups = _readReviewGroups();
    final List<ReviewModel> productReviews =
        List<ReviewModel>.from(groups[review.productId] ?? <ReviewModel>[]);
    productReviews.removeWhere((ReviewModel item) => item.id == review.id);
    productReviews.insert(0, review);
    groups[review.productId] = productReviews;
    await _writeReviewGroups(groups);
  }

  Future<void> incrementHelpfulVote({
    required String productId,
    required String reviewId,
  }) async {
    final Map<String, List<ReviewModel>> groups = _readReviewGroups();
    final List<ReviewModel> productReviews =
        List<ReviewModel>.from(groups[productId] ?? <ReviewModel>[]);
    final List<ReviewModel> updated = productReviews.map((ReviewModel review) {
      if (review.id != reviewId) {
        return review;
      }
      return review.copyWith(helpfulVotes: review.helpfulVotes + 1);
    }).toList();
    groups[productId] = updated;
    await _writeReviewGroups(groups);
  }

  Map<String, List<ReviewModel>> _readReviewGroups() {
    final String? raw = _prefs.getString(_reviewsKey);
    if (raw == null || raw.isEmpty) {
      return <String, List<ReviewModel>>{};
    }
    final Map<String, dynamic> decoded =
        jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (String key, dynamic value) => MapEntry<String, List<ReviewModel>>(
        key,
        (value as List<dynamic>)
            .map(
              (dynamic item) =>
                  ReviewModel.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList(),
      ),
    );
  }

  Future<void> _writeReviewGroups(
    Map<String, List<ReviewModel>> groups,
  ) async {
    final Map<String, dynamic> encoded = groups.map(
      (String key, List<ReviewModel> value) => MapEntry<String, dynamic>(
        key,
        value.map((ReviewModel review) => review.toMap()).toList(),
      ),
    );
    await _prefs.setString(_reviewsKey, jsonEncode(encoded));
  }
}
