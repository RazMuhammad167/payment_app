import 'order.dart';
import 'product.dart';

class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get lineTotal => product.price * quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  OrderItem toOrderItem() {
    return OrderItem(
      productId: product.id,
      title: product.title,
      unitPrice: product.price,
      quantity: quantity,
    );
  }
}
