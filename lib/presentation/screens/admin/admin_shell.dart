// lib/presentation/screens/admin/admin_shell.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_constants.dart';

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 800;

    return Scaffold(
      appBar: isMobile ? _buildMobileAppBar(context) : null,
      drawer: isMobile ? _buildDrawer(context) : null,
      body: isMobile
          ? child
          : Row(
              children: [
                _buildSidebar(context),
                Expanded(child: child),
              ],
            ),
    );
  }

  AppBar _buildMobileAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(AppConstants.secondaryColor),
      title: const Text('لوحة التحكم'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () => _logout(context),
        ),
      ],
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(child: _buildNavItems(context));
  }

  Widget _buildSidebar(BuildContext context) {
    return Container(
      width: 240,
      height: double.infinity,
      color: const Color(AppConstants.secondaryColor),
      child: _buildNavItems(context),
    );
  }

  Widget _buildNavItems(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.path;

    final items = [
      _NavItem('/admin', Icons.dashboard_outlined, 'لوحة الإحصائيات'),
      _NavItem('/admin/products', Icons.inventory_2_outlined, 'المنتجات'),
      _NavItem('/admin/orders', Icons.receipt_long_outlined, 'الطلبات'),
      _NavItem('/admin/reviews', Icons.star_outline, 'التقييمات'),
      _NavItem('/admin/settings', Icons.settings_outlined, 'الإعدادات'),
    ];

    return Column(
      children: [
        // الهيدر
        Container(
          padding: const EdgeInsets.all(20),
          color: const Color(AppConstants.primaryColor),
          child: SafeArea(
            bottom: false,
            child: Row(
              children: [
                const Icon(
                  Icons.admin_panel_settings,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'متجري',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'لوحة التحكم',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 8),

        // عناصر القائمة
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            children: items.map((item) {
              final isActive =
                  currentRoute == item.route ||
                  (item.route != '/admin' &&
                      currentRoute.startsWith(item.route));
              return _buildNavTile(context, item, isActive);
            }).toList(),
          ),
        ),

        // زر تسجيل الخروج
        Padding(
          padding: const EdgeInsets.all(12),
          child: ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: const Text('خروج', style: TextStyle(color: Colors.white70)),
            onTap: () => _logout(context),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavTile(BuildContext ctx, _NavItem item, bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(AppConstants.primaryColor).withOpacity(0.2)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: isActive
            ? Border.all(
                color: const Color(AppConstants.primaryColor).withOpacity(0.5),
              )
            : null,
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          item.icon,
          color: isActive
              ? const Color(AppConstants.accentColor)
              : Colors.white70,
          size: 22,
        ),
        title: Text(
          item.title,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white70,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        onTap: () {
          ctx.go(item.route);
          if (Scaffold.of(ctx).hasDrawer) Navigator.pop(ctx);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_logged_in');
    if (context.mounted) context.go('/admin/login');
  }
}

class _NavItem {
  final String route;
  final IconData icon;
  final String title;
  const _NavItem(this.route, this.icon, this.title);
}
