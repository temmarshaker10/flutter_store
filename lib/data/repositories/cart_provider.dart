// lib/data/repositories/cart_provider.dart

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/order_model.dart';
import '../../core/constants/app_constants.dart';

class CartProvider extends ChangeNotifier {
  late Box<CartItem> _cartBox;
  List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemsCount => _items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => _items.isEmpty;

  double get subtotal => _items.fold(0, (sum, i) => sum + i.totalPrice);
  double get deliveryFee => AppConstants.deliveryFee;
  double get grandTotal => subtotal + deliveryFee;

  Future<void> init() async {
    _cartBox = await Hive.openBox<CartItem>(AppConstants.cartBox);
    _loadFromHive();
  }

  void _loadFromHive() {
    _items = _cartBox.values.toList();
    notifyListeners();
  }

  Future<void> addItem(CartItem newItem) async {
    final existingIndex = _items.indexWhere(
      (i) =>
          i.productId == newItem.productId &&
          i.selectedSize == newItem.selectedSize &&
          i.selectedColor == newItem.selectedColor,
    );

    if (existingIndex >= 0) {
      final existing = _items[existingIndex];
      final updated = existing.copyWith(
        quantity: existing.quantity + newItem.quantity,
      );
      _items[existingIndex] = updated;
      await _cartBox.putAt(existingIndex, updated);
    } else {
      _items.add(newItem);
      await _cartBox.add(newItem);
    }
    notifyListeners();
  }

  Future<void> removeItem(int index) async {
    _items.removeAt(index);
    await _cartBox.deleteAt(index);
    notifyListeners();
  }

  Future<void> updateQuantity(int index, int quantity) async {
    if (quantity <= 0) {
      await removeItem(index);
      return;
    }
    final updated = _items[index].copyWith(quantity: quantity);
    _items[index] = updated;
    await _cartBox.putAt(index, updated);
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items.clear();
    await _cartBox.clear();
    notifyListeners();
  }

  bool isInCart(String productId) =>
      _items.any((i) => i.productId == productId);
}
