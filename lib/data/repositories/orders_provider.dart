// lib/data/repositories/orders_provider.dart

import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import 'firebase_service.dart';

class OrdersProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  List<OrderModel> _orders = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = true;
  String? _error;

  List<OrderModel> get orders => _orders;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<OrderModel> get pendingOrders =>
      _orders.where((o) => o.status == 'pending').toList();
  List<OrderModel> get confirmedOrders =>
      _orders.where((o) => o.status == 'confirmed').toList();
  List<OrderModel> get deliveredOrders =>
      _orders.where((o) => o.status == 'delivered').toList();

  void initStream() {
    _service.getOrdersStream().listen(
      (orders) {
        _orders = orders;
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<String> createOrder(OrderModel order) async {
    return await _service.createOrder(order);
  }

  Future<void> updateStatus(
    String orderId,
    String status, {
    String? notes,
  }) async {
    await _service.updateOrderStatus(orderId, status, adminNotes: notes);
  }

  Future<void> loadStats() async {
    _stats = await _service.getOrderStats();
    notifyListeners();
  }

  // إحصائيات المبيعات حسب الأيام
  Map<String, double> getSalesByDay(int days) {
    final Map<String, double> result = {};
    final now = DateTime.now();
    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final key = '${date.day}/${date.month}';
      result[key] = 0;
    }
    for (final order in _orders) {
      if (order.status == 'delivered') {
        final dayDiff = now.difference(order.createdAt).inDays;
        if (dayDiff < days) {
          final key = '${order.createdAt.day}/${order.createdAt.month}';
          result[key] = (result[key] ?? 0) + order.grandTotal;
        }
      }
    }
    return result;
  }

  // أكثر الولايات طلباً
  Map<String, int> getTopWilayas() {
    final Map<String, int> result = {};
    for (final order in _orders) {
      result[order.wilaya] = (result[order.wilaya] ?? 0) + 1;
    }
    final sorted = Map.fromEntries(
      result.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return Map.fromEntries(sorted.entries.take(5));
  }
}
