import '../../core/utils/parsers.dart';
import 'address.dart';

enum OrderStatus {
  pending,
  processing,
  shipped,
  delivered,
  cancelled,
}

extension OrderStatusX on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.processing:
        return 'Processing';
      case OrderStatus.shipped:
        return 'Shipped';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  int get progressIndex {
    switch (this) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.processing:
        return 1;
      case OrderStatus.shipped:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return 0;
    }
  }
}

enum CheckoutPaymentOption {
  stripeCard,
  wallet,
  cashOnDelivery,
}

extension CheckoutPaymentOptionX on CheckoutPaymentOption {
  String get label {
    switch (this) {
      case CheckoutPaymentOption.stripeCard:
        return 'Stripe Card';
      case CheckoutPaymentOption.wallet:
        return 'Wallet';
      case CheckoutPaymentOption.cashOnDelivery:
        return 'Cash on Delivery';
    }
  }
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.title,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String title;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'title': title,
      'unitPrice': unitPrice,
      'quantity': quantity,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      unitPrice: parseDouble(map['unitPrice']),
      quantity: parseInt(map['quantity']),
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.shippingFee,
    required this.discount,
    required this.total,
    required this.address,
    required this.paymentOption,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.customerEmail,
    this.transactionId,
  });

  final String id;
  final String userId;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double shippingFee;
  final double discount;
  final double total;
  final Address address;
  final CheckoutPaymentOption paymentOption;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String customerEmail;
  final String? transactionId;

  bool get canCancel =>
      status == OrderStatus.pending || status == OrderStatus.processing;

  OrderModel copyWith({
    OrderStatus? status,
    DateTime? updatedAt,
    String? transactionId,
  }) {
    return OrderModel(
      id: id,
      userId: userId,
      items: items,
      subtotal: subtotal,
      tax: tax,
      shippingFee: shippingFee,
      discount: discount,
      total: total,
      address: address,
      paymentOption: paymentOption,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      customerEmail: customerEmail,
      transactionId: transactionId ?? this.transactionId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'items': items.map((OrderItem item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'shippingFee': shippingFee,
      'discount': discount,
      'total': total,
      'address': address.toMap(),
      'paymentOption': paymentOption.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'customerEmail': customerEmail,
      'transactionId': transactionId,
    };
  }

  Map<String, dynamic> toEmailPayload() {
    return <String, dynamic>{
      'orderId': id,
      'customerName': address.fullName,
      'customerEmail': customerEmail,
      'deliveryAddress': address.fullAddress,
      'total': total,
      'items': items
          .map(
            (OrderItem item) => <String, dynamic>{
              'title': item.title,
              'quantity': item.quantity,
              'unitPrice': item.unitPrice,
              'total': item.lineTotal,
            },
          )
          .toList(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final List<dynamic> rawItems = map['items'] as List<dynamic>? ?? <dynamic>[];
    return OrderModel(
      id: map['id']?.toString() ?? '',
      userId: map['userId']?.toString() ?? '',
      items: rawItems
          .map(
            (dynamic item) =>
                OrderItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
      subtotal: parseDouble(map['subtotal']),
      tax: parseDouble(map['tax']),
      shippingFee: parseDouble(map['shippingFee']),
      discount: parseDouble(map['discount']),
      total: parseDouble(map['total']),
      address: Address.fromMap(
        Map<String, dynamic>.from(map['address'] as Map? ?? <String, dynamic>{}),
      ),
      paymentOption: CheckoutPaymentOption.values.firstWhere(
        (CheckoutPaymentOption option) => option.name == map['paymentOption'],
        orElse: () => CheckoutPaymentOption.stripeCard,
      ),
      status: OrderStatus.values.firstWhere(
        (OrderStatus status) => status.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      createdAt: parseDate(map['createdAt']),
      updatedAt: parseDate(map['updatedAt']),
      customerEmail: map['customerEmail']?.toString() ?? '',
      transactionId: map['transactionId']?.toString(),
    );
  }
}
