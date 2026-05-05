import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_config.dart';
import '../data/models/address.dart';
import '../data/models/cart_item.dart';
import '../data/models/order.dart';
import '../data/models/payment_transaction.dart';
import '../data/models/product.dart';
import '../data/services/catalog_service.dart';
import '../data/services/order_service.dart';
import '../data/services/payment_service.dart';

enum DiscountKind {
  percentage10,
  flat20,
  freeShipping,
}

class AppliedDiscount {
  const AppliedDiscount({
    required this.code,
    required this.kind,
  });

  final String code;
  final DiscountKind kind;
}

class CartProvider extends ChangeNotifier {
  CartProvider({
    required CatalogService catalogService,
    required OrderService orderService,
    required PaymentService paymentService,
  })  : _catalogService = catalogService,
        _orderService = orderService,
        _paymentService = paymentService;

  final CatalogService _catalogService;
  final OrderService _orderService;
  final PaymentService _paymentService;
  final Map<String, CartItem> _cartItems = <String, CartItem>{};
  final Uuid _uuid = const Uuid();

  final TextEditingController discountController = TextEditingController();

  List<Product> products = <Product>[];
  bool isLoadingProducts = false;
  bool isPlacingOrder = false;
  Address? deliveryAddress;
  CheckoutPaymentOption selectedPaymentOption =
      CheckoutPaymentOption.stripeCard;
  AppliedDiscount? _appliedDiscount;
  String? couponMessage;
  bool couponError = false;
  String? checkoutError;

  List<CartItem> get cartItems => _cartItems.values.toList();

  int get totalItemsCount =>
      _cartItems.values.fold<int>(0, (int total, CartItem item) => total + item.quantity);

  double get subtotal => _cartItems.values.fold<double>(
        0,
        (double total, CartItem item) => total + item.lineTotal,
      );

  double get tax => subtotal * 0.10;

  double get baseShippingFee {
    if (_cartItems.isEmpty) {
      return 0;
    }
    if (subtotal >= 200) {
      return 0;
    }
    return 15;
  }

  double get shippingFee {
    if (_appliedDiscount?.kind == DiscountKind.freeShipping) {
      return 0;
    }
    return baseShippingFee;
  }

  double get discountAmount {
    if (_appliedDiscount == null) {
      return 0;
    }
    switch (_appliedDiscount!.kind) {
      case DiscountKind.percentage10:
        return subtotal * 0.10;
      case DiscountKind.flat20:
        return subtotal >= 100 ? 20 : 0;
      case DiscountKind.freeShipping:
        return 0;
    }
  }

  double get total => math.max(0, subtotal + tax + shippingFee - discountAmount);

  String? get appliedDiscountCode => _appliedDiscount?.code;

  List<String> get availableDiscountCodes =>
      const <String>['SAVE10', 'FLAT20', 'FREESHIP'];

  bool get isLivePaymentFlow => _paymentService.isLiveMode;

  Future<void> loadProducts() async {
    isLoadingProducts = true;
    notifyListeners();
    products = await _catalogService.fetchProducts();
    isLoadingProducts = false;
    notifyListeners();
  }

  void addToCart(Product product) {
    final CartItem? current = _cartItems[product.id];
    if (current == null) {
      _cartItems[product.id] = CartItem(product: product, quantity: 1);
    } else {
      _cartItems[product.id] = current.copyWith(quantity: current.quantity + 1);
    }
    notifyListeners();
  }

  void incrementQuantity(String productId) {
    final CartItem? current = _cartItems[productId];
    if (current == null) {
      return;
    }
    _cartItems[productId] = current.copyWith(quantity: current.quantity + 1);
    notifyListeners();
  }

  void decrementQuantity(String productId) {
    final CartItem? current = _cartItems[productId];
    if (current == null) {
      return;
    }
    if (current.quantity <= 1) {
      _cartItems.remove(productId);
    } else {
      _cartItems[productId] = current.copyWith(quantity: current.quantity - 1);
    }
    notifyListeners();
  }

  void applyDiscountCode() {
    final String code = discountController.text.trim().toUpperCase();
    couponMessage = null;
    couponError = false;

    switch (code) {
      case 'SAVE10':
        _appliedDiscount = const AppliedDiscount(
          code: 'SAVE10',
          kind: DiscountKind.percentage10,
        );
        couponMessage = 'SAVE10 applied: 10% discount added.';
        break;
      case 'FLAT20':
        if (subtotal < 100) {
          couponError = true;
          couponMessage = 'FLAT20 needs at least \$100 subtotal.';
        } else {
          _appliedDiscount = const AppliedDiscount(
            code: 'FLAT20',
            kind: DiscountKind.flat20,
          );
          couponMessage = 'FLAT20 applied: \$20 discount added.';
        }
        break;
      case 'FREESHIP':
        _appliedDiscount = const AppliedDiscount(
          code: 'FREESHIP',
          kind: DiscountKind.freeShipping,
        );
        couponMessage = 'FREESHIP applied: shipping is now free.';
        break;
      default:
        couponError = true;
        _appliedDiscount = null;
        couponMessage = 'Invalid discount code. Try SAVE10, FLAT20, or FREESHIP.';
        break;
    }

    notifyListeners();
  }

  void setAddress(Address address) {
    deliveryAddress = address;
    notifyListeners();
  }

  void setPaymentOption(CheckoutPaymentOption option) {
    selectedPaymentOption = option;
    notifyListeners();
  }

  Future<OrderModel?> placeOrder() async {
    if (_cartItems.isEmpty) {
      checkoutError = 'Your cart is empty.';
      notifyListeners();
      return null;
    }
    if (deliveryAddress == null) {
      checkoutError = 'Please add a delivery address first.';
      notifyListeners();
      return null;
    }

    isPlacingOrder = true;
    checkoutError = null;
    notifyListeners();

    try {
      final String orderId = _uuid.v4();
      PaymentTransaction? transaction;

      if (selectedPaymentOption == CheckoutPaymentOption.stripeCard) {
        transaction = await _paymentService.payWithPaymentSheet(
          amount: total,
          customerName: deliveryAddress!.fullName,
          customerEmail: deliveryAddress!.email,
          orderId: orderId,
        );
      }

      final OrderModel order = OrderModel(
        id: orderId,
        userId: AppConfig.demoUserId,
        items: cartItems.map((CartItem item) => item.toOrderItem()).toList(),
        subtotal: subtotal,
        tax: tax,
        shippingFee: shippingFee,
        discount: discountAmount,
        total: total,
        address: deliveryAddress!,
        paymentOption: selectedPaymentOption,
        status: selectedPaymentOption == CheckoutPaymentOption.cashOnDelivery
            ? OrderStatus.pending
            : OrderStatus.processing,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        customerEmail: deliveryAddress!.email,
        transactionId: transaction?.id,
      );

      await _orderService.placeOrder(order);
      clearCart();
      return order;
    } catch (error) {
      checkoutError = error.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      isPlacingOrder = false;
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    discountController.clear();
    _appliedDiscount = null;
    deliveryAddress = null;
    selectedPaymentOption = CheckoutPaymentOption.stripeCard;
    couponMessage = null;
    couponError = false;
    notifyListeners();
  }

  @override
  void dispose() {
    discountController.dispose();
    super.dispose();
  }
}
