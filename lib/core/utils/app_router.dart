// lib/core/utils/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/products/products_screen.dart';
import '../../presentation/screens/product_detail/product_detail_screen.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/checkout/checkout_screen.dart';
import '../../presentation/screens/reviews/reviews_screen.dart';
import '../../presentation/screens/contact/contact_screen.dart';
import '../../presentation/screens/admin/admin_login_screen.dart';
import '../../presentation/screens/admin/admin_shell.dart';
import '../../presentation/screens/admin/dashboard/dashboard_screen.dart';
import '../../presentation/screens/admin/products/admin_products_screen.dart';
import '../../presentation/screens/admin/products/add_edit_product_screen.dart';
import '../../presentation/screens/admin/orders/admin_orders_screen.dart';
import '../../presentation/screens/admin/reviews/admin_reviews_screen.dart';
import '../../presentation/screens/admin/settings/admin_settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('الصفحة غير موجودة: ${state.error}')),
    ),
    routes: [
      // ==================== الموقع الرئيسي ====================
      GoRoute(
        path: '/',
        name: 'home',
        builder: (ctx, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/products',
        name: 'products',
        builder: (ctx, state) {
          final category = state.uri.queryParameters['category'];
          return ProductsScreen(initialCategory: category);
        },
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (ctx, state) =>
            ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (ctx, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (ctx, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/reviews',
        name: 'reviews',
        builder: (ctx, state) => const ReviewsScreen(),
      ),
      GoRoute(
        path: '/contact',
        name: 'contact',
        builder: (ctx, state) => const ContactScreen(),
      ),

      // ==================== لوحة التحكم ====================
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (ctx, state) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (ctx, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/admin',
            name: 'admin-dashboard',
            builder: (ctx, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/admin/products',
            name: 'admin-products',
            builder: (ctx, state) => const AdminProductsScreen(),
          ),
          GoRoute(
            path: '/admin/products/add',
            name: 'admin-add-product',
            builder: (ctx, state) => const AddEditProductScreen(),
          ),
          GoRoute(
            path: '/admin/products/edit/:id',
            name: 'admin-edit-product',
            builder: (ctx, state) =>
                AddEditProductScreen(productId: state.pathParameters['id']),
          ),
          GoRoute(
            path: '/admin/orders',
            name: 'admin-orders',
            builder: (ctx, state) => const AdminOrdersScreen(),
          ),
          GoRoute(
            path: '/admin/reviews',
            name: 'admin-reviews',
            builder: (ctx, state) => const AdminReviewsScreen(),
          ),
          GoRoute(
            path: '/admin/settings',
            name: 'admin-settings',
            builder: (ctx, state) => const AdminSettingsScreen(),
          ),
        ],
      ),
    ],
  );
}
