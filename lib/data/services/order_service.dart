import '../models/order.dart';
import 'backend_service.dart';
import 'local_storage_service.dart';

class OrderService {
  OrderService({
    required LocalStorageService storage,
    required BackendService backendService,
  })  : _storage = storage,
        _backendService = backendService;

  final LocalStorageService _storage;
  final BackendService _backendService;

  Future<List<OrderModel>> fetchUserOrders() {
    return _storage.loadOrders();
  }

  Future<OrderModel> placeOrder(OrderModel order) async {
    await _storage.saveOrder(order);
    try {
      await _backendService.sendOrderConfirmation(order);
    } catch (_) {
      // Order persistence should not fail if email delivery is unavailable.
    }
    return order;
  }

  Future<OrderModel> cancelOrder(OrderModel order) async {
    if (!order.canCancel) {
      throw Exception(
        'Only pending or processing orders can be cancelled.',
      );
    }

    final OrderModel updatedOrder = order.copyWith(
      status: OrderStatus.cancelled,
      updatedAt: DateTime.now(),
    );
    await _storage.saveOrder(updatedOrder);
    return updatedOrder;
  }
}
