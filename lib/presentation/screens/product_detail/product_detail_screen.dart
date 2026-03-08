// lib/presentation/screens/product_detail/product_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../data/models/product_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/products_provider.dart';
import '../../../data/repositories/cart_provider.dart';
import '../../../core/constants/app_constants.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  ProductModel? _product;
  String? _selectedSize;
  String? _selectedColor;
  int _quantity = 1;
  int _currentImage = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    final provider = context.read<ProductsProvider>();
    final found = provider.allProducts
        .where((p) => p.id == widget.productId)
        .firstOrNull;

    if (found != null) {
      setState(() {
        _product = found;
        _isLoading = false;
        if (found.sizes.isNotEmpty) _selectedSize = found.sizes.first;
        if (found.colors.isNotEmpty) _selectedColor = found.colors.first;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المنتج')),
        body: const Center(child: Text('المنتج غير موجود')),
      );
    }

    final p = _product!;
    final allImages = [
      p.imageUrl,
      ...p.additionalImages,
    ].where((img) => img.isNotEmpty).toList();

    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          Consumer<CartProvider>(
            builder: (ctx, cart, _) => Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart_outlined),
                  onPressed: () => ctx.go('/cart'),
                ),
                if (cart.itemsCount > 0)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${cart.itemsCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصور
            _buildImageSection(allImages),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الاسم والسعر
                  _buildNameAndPrice(p),
                  const Divider(height: 24),

                  // المقاسات
                  if (p.sizes.isNotEmpty) ...[
                    _buildSizesSection(p),
                    const SizedBox(height: 16),
                  ],

                  // الألوان
                  if (p.colors.isNotEmpty) ...[
                    _buildColorsSection(p),
                    const SizedBox(height: 16),
                  ],

                  // الكمية
                  _buildQuantitySection(),
                  const Divider(height: 24),

                  // الوصف
                  _buildDescription(p),
                  const SizedBox(height: 16),

                  // أزرار الطلب
                  _buildActionButtons(p),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection(List<String> images) {
    return Column(
      children: [
        Container(
          height: 320,
          color: Colors.white,
          child: images.length > 1
              ? PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _currentImage = i),
                  itemBuilder: (_, i) => Image.network(
                    images[i],
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('🛍️', style: TextStyle(fontSize: 80)),
                    ),
                  ),
                )
              : images.isNotEmpty
              ? Image.network(
                  images.first,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('🛍️', style: TextStyle(fontSize: 80)),
                  ),
                )
              : const Center(
                  child: Text('🛍️', style: TextStyle(fontSize: 80)),
                ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (i) => Container(
                width: _currentImage == i ? 16 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: _currentImage == i
                      ? const Color(AppConstants.primaryColor)
                      : const Color(0xFFDEE2E6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _buildNameAndPrice(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.name, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${p.finalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(AppConstants.primaryColor),
                fontWeight: FontWeight.w800,
              ),
            ),
            if (p.hasDiscount) ...[
              const SizedBox(width: 8),
              Text(
                '${p.price.toStringAsFixed(0)} ${AppConstants.currency}',
                style: const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: Color(AppConstants.textLight),
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(AppConstants.errorColor),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'خصم ${p.discountPercentage.toInt()}%',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        if (p.reviewCount > 0)
          Row(
            children: [
              RatingBarIndicator(
                rating: p.rating,
                itemBuilder: (_, __) => const Icon(
                  Icons.star,
                  color: Color(AppConstants.accentColor),
                ),
                itemSize: 18,
              ),
              const SizedBox(width: 6),
              Text(
                '${p.rating.toStringAsFixed(1)} (${p.reviewCount} تقييم)',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildSizesSection(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المقاس:', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: p.sizes.map((size) {
            final isSelected = _selectedSize == size;
            return GestureDetector(
              onTap: () => setState(() => _selectedSize = size),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(AppConstants.primaryColor)
                      : Colors.white,
                  border: Border.all(
                    color: isSelected
                        ? const Color(AppConstants.primaryColor)
                        : const Color(0xFFDEE2E6),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(AppConstants.textDark),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildColorsSection(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'اللون: $_selectedColor',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: p.colors.map((color) {
            final isSelected = _selectedColor == color;
            final colorValue = AppConstants.defaultColors[color] ?? 0xFF888888;
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = color),
              child: Tooltip(
                message: color,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(colorValue),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? const Color(AppConstants.primaryColor)
                          : Colors.transparent,
                      width: 3,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: Color(colorValue).withOpacity(0.5),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuantitySection() {
    return Row(
      children: [
        Text('الكمية:', style: Theme.of(context).textTheme.titleLarge),
        const Spacer(),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFDEE2E6)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove),
                onPressed: _quantity > 1
                    ? () => setState(() => _quantity--)
                    : null,
              ),
              Text('$_quantity', style: Theme.of(context).textTheme.titleLarge),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () => setState(() => _quantity++),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(ProductModel p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الوصف', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text(
          p.description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(AppConstants.textLight),
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ProductModel p) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _addToCart,
          icon: const Icon(Icons.shopping_cart_outlined),
          label: const Text('أضف إلى السلة'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _buyNow,
          icon: const Icon(Icons.flash_on),
          label: const Text('اشتري الآن'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(double.infinity, 52),
          ),
        ),
      ],
    );
  }

  void _addToCart() {
    if (_product == null) return;

    if (_product!.sizes.isNotEmpty && _selectedSize == null) {
      _showError('الرجاء اختيار المقاس');
      return;
    }
    if (_product!.colors.isNotEmpty && _selectedColor == null) {
      _showError('الرجاء اختيار اللون');
      return;
    }

    final item = CartItem(
      productId: _product!.id,
      productName: _product!.name,
      productImage: _product!.imageUrl,
      price: _product!.finalPrice,
      selectedSize: _selectedSize ?? '',
      selectedColor: _selectedColor ?? '',
      quantity: _quantity,
    );

    context.read<CartProvider>().addItem(item);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('تم الإضافة إلى السلة ✓'),
        backgroundColor: const Color(AppConstants.primaryColor),
        action: SnackBarAction(
          label: 'عرض السلة',
          textColor: Colors.white,
          onPressed: () => context.go('/cart'),
        ),
      ),
    );
  }

  void _buyNow() {
    _addToCart();
    context.go('/cart');
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(AppConstants.errorColor),
      ),
    );
  }
}
