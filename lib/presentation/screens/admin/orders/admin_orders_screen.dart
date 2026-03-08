// lib/presentation/screens/admin/orders/admin_orders_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/order_model.dart';
import '../../../../data/repositories/orders_provider.dart';
import '../../../../core/constants/app_constants.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _filterStatus = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('إدارة الطلبات'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildStatusFilter(),
          Expanded(child: _buildOrdersList()),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    final filters = [
      {'key': 'all', 'label': 'الكل'},
      ...AppConstants.orderStatuses.entries.map(
        (e) => {'key': e.key, 'label': e.value},
      ),
    ];

    return Container(
      height: 50,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: filters.length,
        itemBuilder: (_, i) {
          final f = filters[i];
          final isSelected = _filterStatus == f['key'];
          return GestureDetector(
            onTap: () => setState(() => _filterStatus = f['key']!),
            child: Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(AppConstants.primaryColor)
                    : const Color(0xFFF1F3F5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                f['label']!,
                style: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrdersList() {
    return Consumer<OrdersProvider>(
      builder: (ctx, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final orders = _filterStatus == 'all'
            ? provider.orders
            : provider.orders.where((o) => o.status == _filterStatus).toList();

        if (orders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('📋', style: TextStyle(fontSize: 48)),
                SizedBox(height: 8),
                Text('لا توجد طلبات'),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: orders.length,
          itemBuilder: (_, i) => _OrderCard(order: orders[i]),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final OrderModel order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColor = Color(
      AppConstants.orderStatusColors[order.status] ?? AppConstants.primaryColor,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الهيدر
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.customerName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    AppConstants.orderStatuses[order.status] ?? order.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // التفاصيل
            Row(
              children: [
                const Icon(
                  Icons.phone,
                  size: 14,
                  color: Color(AppConstants.textLight),
                ),
                const SizedBox(width: 4),
                Text(
                  order.customerPhone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.location_on,
                  size: 14,
                  color: Color(AppConstants.textLight),
                ),
                const SizedBox(width: 4),
                Text(
                  order.wilaya,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              order.address,
              style: Theme.of(context).textTheme.bodySmall,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const Divider(height: 16),

            // المنتجات
            ...order.items
                .take(2)
                .map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.productName} × ${item.quantity}',
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${item.totalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
            if (order.items.length > 2)
              Text(
                'و ${order.items.length - 2} منتج آخر...',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(AppConstants.primaryColor),
                ),
              ),

            const Divider(height: 16),

            // المجموع وأزرار التحكم
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المجموع: ${order.grandTotal.toStringAsFixed(0)} ${AppConstants.currency}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: const Color(AppConstants.primaryColor),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _formatDate(order.createdAt),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showStatusDialog(context),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('تغيير الحالة'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }

  void _showStatusDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تغيير حالة الطلب'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: AppConstants.orderStatuses.entries.map((e) {
            final color = Color(
              AppConstants.orderStatusColors[e.key] ??
                  AppConstants.primaryColor,
            );
            return ListTile(
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              title: Text(e.value),
              selected: order.status == e.key,
              selectedTileColor: color.withOpacity(0.1),
              onTap: () {
                context.read<OrdersProvider>().updateStatus(order.id, e.key);
                Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }
}
