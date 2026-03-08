// lib/presentation/screens/admin/dashboard/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../data/repositories/orders_provider.dart';
import '../../../../data/repositories/products_provider.dart';
import '../../../../core/constants/app_constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrdersProvider>().loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('لوحة الإحصائيات'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<OrdersProvider>().loadStats(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Consumer2<OrdersProvider, ProductsProvider>(
            builder: (ctx, orders, products, _) {
              final stats = orders.stats;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatCards(stats, products, orders),
                  const SizedBox(height: 24),
                  _buildSalesChart(orders),
                  const SizedBox(height: 24),
                  _buildOrderStatusChart(orders),
                  const SizedBox(height: 24),
                  _buildTopWilayas(orders),
                  const SizedBox(height: 24),
                  _buildRecentOrders(orders),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatCards(
    Map<String, dynamic> stats,
    ProductsProvider products,
    OrdersProvider orders,
  ) {
    final cards = [
      _StatCard(
        title: 'إجمالي الطلبات',
        value: '${stats['totalOrders'] ?? 0}',
        icon: '📦',
        color: const Color(AppConstants.primaryColor),
      ),
      _StatCard(
        title: 'الطلبات المعلقة',
        value: '${stats['pendingOrders'] ?? 0}',
        icon: '⏳',
        color: const Color(AppConstants.accentColor),
      ),
      _StatCard(
        title: 'إجمالي الإيرادات',
        value:
            '${(stats['totalRevenue'] ?? 0).toStringAsFixed(0)} ${AppConstants.currency}',
        icon: '💰',
        color: const Color(AppConstants.successColor),
      ),
      _StatCard(
        title: 'عدد المنتجات',
        value: '${products.allProducts.length}',
        icon: '🛍️',
        color: const Color(AppConstants.secondaryColor),
      ),
    ];

    final crossAxisCount = MediaQuery.of(context).size.width > 800 ? 4 : 2;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) => _buildStatCard(cards[i]),
    );
  }

  Widget _buildStatCard(_StatCard card) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: card.color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(card.icon, style: const TextStyle(fontSize: 28)),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: card.color,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                card.value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: card.color,
                ),
              ),
              Text(card.title, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSalesChart(OrdersProvider orders) {
    final salesData = orders.getSalesByDay(7);
    if (salesData.isEmpty) return const SizedBox();

    final spots = salesData.entries.toList().asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.value);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المبيعات - آخر 7 أيام',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, _) {
                          final keys = salesData.keys.toList();
                          final idx = value.toInt();
                          if (idx < keys.length) {
                            return Text(
                              keys[idx],
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(AppConstants.primaryColor),
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(
                          AppConstants.primaryColor,
                        ).withOpacity(0.1),
                      ),
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderStatusChart(OrdersProvider orders) {
    final statusCounts = <String, int>{};
    for (final order in orders.orders) {
      statusCounts[order.status] = (statusCounts[order.status] ?? 0) + 1;
    }
    if (statusCounts.isEmpty) return const SizedBox();

    final sections = statusCounts.entries.map((e) {
      final color = Color(
        AppConstants.orderStatusColors[e.key] ?? AppConstants.primaryColor,
      );
      return PieChartSectionData(
        value: e.value.toDouble(),
        title: '${AppConstants.orderStatuses[e.key] ?? e.key}\n${e.value}',
        color: color,
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'توزيع حالات الطلبات',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 30,
                  sectionsSpace: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopWilayas(OrdersProvider orders) {
    final wilayas = orders.getTopWilayas();
    if (wilayas.isEmpty) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'أكثر الولايات طلباً 📍',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...wilayas.entries.map((e) {
              final maxVal = wilayas.values.first;
              final percent = e.value / maxVal;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          e.key,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '${e.value} طلب',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: percent,
                      backgroundColor: const Color(0xFFE9ECEF),
                      valueColor: const AlwaysStoppedAnimation(
                        Color(AppConstants.primaryColor),
                      ),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders(OrdersProvider orders) {
    final recent = orders.orders.take(5).toList();
    if (recent.isEmpty) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('آخر الطلبات', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            ...recent.map((order) {
              final statusColor = Color(
                AppConstants.orderStatusColors[order.status] ??
                    AppConstants.primaryColor,
              );
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: statusColor.withOpacity(0.15),
                  child: Text(
                    order.customerName[0],
                    style: TextStyle(color: statusColor),
                  ),
                ),
                title: Text(
                  order.customerName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  '${order.wilaya} - ${order.grandTotal.toStringAsFixed(0)} ${AppConstants.currency}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                trailing: Container(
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
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatCard {
  final String title, value, icon;
  final Color color;
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
}
