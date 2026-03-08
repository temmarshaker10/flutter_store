// lib/presentation/screens/cart/cart_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/cart_provider.dart';
import '../../../core/constants/app_constants.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سلة التسوق'),
        actions: [
          Consumer<CartProvider>(
            builder: (_, cart, __) => cart.isEmpty
                ? const SizedBox()
                : TextButton(
                    onPressed: () => _showClearDialog(context, cart),
                    child: const Text(
                      'مسح الكل',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (ctx, cart, _) {
          if (cart.isEmpty) return _buildEmptyCart(context);

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) => _buildCartItem(context, cart, i),
                ),
              ),
              _buildOrderSummary(context, cart),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCartItem(BuildContext context, CartProvider cart, int index) {
    final item = cart.items[index];
    return Dismissible(
      key: Key('${item.productId}_${item.selectedSize}_${item.selectedColor}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => cart.removeItem(index),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        color: const Color(AppConstants.errorColor),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // صورة المنتج
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.productImage.isNotEmpty
                    ? Image.network(
                        item.productImage,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _imagePlaceholder(),
                      )
                    : _imagePlaceholder(),
              ),
              const SizedBox(width: 12),

              // تفاصيل المنتج
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (item.selectedSize.isNotEmpty)
                          _badge(context, item.selectedSize),
                        if (item.selectedColor.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          _badge(context, item.selectedColor),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${item.totalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(AppConstants.primaryColor),
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        // التحكم في الكمية
                        Row(
                          children: [
                            _qtyButton(context, Icons.remove, () {
                              cart.updateQuantity(index, item.quantity - 1);
                            }),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              child: Text(
                                '${item.quantity}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            _qtyButton(context, Icons.add, () {
                              cart.updateQuantity(index, item.quantity + 1);
                            }),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary(BuildContext context, CartProvider cart) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Column(
        children: [
          _summaryRow(
            context,
            'المجموع الفرعي',
            '${cart.subtotal.toStringAsFixed(0)} ${AppConstants.currency}',
          ),
          _summaryRow(
            context,
            'رسوم التوصيل',
            '${cart.deliveryFee.toStringAsFixed(0)} ${AppConstants.currency}',
          ),
          const Divider(height: 16),
          _summaryRow(
            context,
            'المجموع الكلي',
            '${cart.grandTotal.toStringAsFixed(0)} ${AppConstants.currency}',
            isBold: true,
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => context.go('/checkout'),
            icon: const Icon(Icons.payment),
            label: Text('إتمام الطلب (${cart.itemsCount} منتج)'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCart(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🛒', style: TextStyle(fontSize: 72)),
          const SizedBox(height: 16),
          Text(
            'السلة فارغة',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'أضف منتجات للسلة لإتمام الطلب',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/products'),
            style: ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
            child: const Text('تسوق الآن'),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    BuildContext ctx,
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isBold ? ctx.textTheme.titleLarge : ctx.textTheme.bodyMedium,
          ),
          Text(
            value,
            style:
                (isBold ? ctx.textTheme.titleLarge : ctx.textTheme.bodyMedium)
                    ?.copyWith(
                      color: isBold
                          ? const Color(AppConstants.primaryColor)
                          : null,
                      fontWeight: isBold ? FontWeight.w700 : null,
                    ),
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall),
    );
  }

  Widget _qtyButton(BuildContext ctx, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFDEE2E6)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 80,
      height: 80,
      color: const Color(0xFFF1F3F5),
      child: const Center(child: Text('🛍️', style: TextStyle(fontSize: 32))),
    );
  }

  void _showClearDialog(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('مسح السلة'),
        content: const Text('هل تريد إزالة جميع المنتجات من السلة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              cart.clearCart();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppConstants.errorColor),
            ),
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }
}

extension on BuildContext {
  TextTheme get textTheme => Theme.of(this).textTheme;
}
