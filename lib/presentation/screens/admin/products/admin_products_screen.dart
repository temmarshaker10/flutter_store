// lib/presentation/screens/admin/products/admin_products_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/repositories/products_provider.dart';
import '../../../../core/constants/app_constants.dart';

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('إدارة المنتجات'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
        actions: [
          ElevatedButton.icon(
            onPressed: () => context.go('/admin/products/add'),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('إضافة منتج'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Consumer<ProductsProvider>(
        builder: (ctx, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.allProducts.isEmpty) {
            return _buildEmpty(context);
          }
          return _buildProductsList(context, provider);
        },
      ),
    );
  }

  Widget _buildProductsList(BuildContext ctx, ProductsProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.allProducts.length,
      itemBuilder: (_, i) {
        final p = provider.allProducts[i];
        return _ProductAdminCard(product: p);
      },
    );
  }

  Widget _buildEmpty(BuildContext ctx) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('📦', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 12),
          Text('لا توجد منتجات', style: Theme.of(ctx).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ctx.go('/admin/products/add'),
            child: const Text('إضافة منتج جديد'),
          ),
        ],
      ),
    );
  }
}

class _ProductAdminCard extends StatelessWidget {
  final ProductModel product;
  const _ProductAdminCard({required this.product});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // الصورة
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.imageUrl.isNotEmpty
                  ? Image.network(
                      product.imageUrl,
                      width: 72,
                      height: 72,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            const SizedBox(width: 12),

            // التفاصيل
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (product.isFeatured)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Text('⭐', style: TextStyle(fontSize: 14)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.category,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${product.finalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: const Color(AppConstants.primaryColor),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (product.hasDiscount) ...[
                        const SizedBox(width: 6),
                        Text(
                          '${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            fontSize: 11,
                            color: Color(AppConstants.textLight),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // الأزرار
            Column(
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Color(AppConstants.primaryColor),
                  ),
                  onPressed: () =>
                      context.go('/admin/products/edit/${product.id}'),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(AppConstants.errorColor),
                  ),
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
    width: 72,
    height: 72,
    color: const Color(0xFFF1F3F5),
    child: const Center(child: Text('🛍️', style: TextStyle(fontSize: 28))),
  );

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف المنتج'),
        content: Text('هل تريد حذف "${product.name}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<ProductsProvider>().deleteProduct(product.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('تم حذف المنتج')));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(AppConstants.errorColor),
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
