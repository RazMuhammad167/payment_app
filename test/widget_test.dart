import 'package:flutter_test/flutter_test.dart';
import 'package:payment_app/data/models/order.dart';

void main() {
  test('order status labels stay stable', () {
    expect(OrderStatus.pending.label, 'Pending');
    expect(OrderStatus.delivered.label, 'Delivered');
  });
}
