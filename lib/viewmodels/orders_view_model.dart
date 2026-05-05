import 'package:flutter/material.dart';

import '../data/models/order.dart';
import '../data/services/order_service.dart';

class OrdersProvider extends ChangeNotifier {
  OrdersProvider({
    required OrderService orderService,
  }) : _orderService = orderService;

  final OrderService _orderService;

  List<OrderModel> orders = <OrderModel>[];
  bool isLoading = false;
  String? errorMessage;

  Future<void> fetchUserOrders() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      orders = await _orderService.fetchUserOrders();
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  OrderModel? findById(String id) {
    for (final OrderModel order in orders) {
      if (order.id == id) {
        return order;
      }
    }
    return null;
  }

  void insertOrder(OrderModel order) {
    orders.removeWhere((OrderModel item) => item.id == order.id);
    orders.insert(0, order);
    notifyListeners();
  }

  Future<bool> cancelOrder(OrderModel order) async {
    try {
      final OrderModel updatedOrder = await _orderService.cancelOrder(order);
      insertOrder(updatedOrder);
      errorMessage = null;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = error.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
