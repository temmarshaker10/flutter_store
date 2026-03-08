// lib/presentation/screens/home/home_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../data/repositories/products_provider.dart';
import '../../../data/repositories/cart_provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/product_card.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/store_app_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentBanner = 0;

  final List<Map<String, String>> _banners = [
    {
      'title': 'مجموعة الصيف الجديدة',
      'subtitle': 'خصومات تصل إلى 50%',
      'color': '2A9D8F',
    },
    {
      'title': 'أحدث الموديلات',
      'subtitle': 'توصيل لجميع الولايات',
      'color': '264653',
    },
    {
      'title': 'جودة عالية وأسعار مناسبة',
      'subtitle': 'دفع عند الاستلام',
      'color': 'E76F51',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StoreAppBar(
        showSearch: true,
        onSearchTap: () => context.go('/products'),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<ProductsProvider>().initStreams();
        },
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBannerSlider(),
              _buildCategoryGrid(),
              _buildFeaturedProducts(),
              _buildDeliveryInfo(),
              _buildReviewsPreview(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== البانر ====================
  Widget _buildBannerSlider() {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 200,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 4),
            viewportFraction: 1.0,
            onPageChanged: (i, _) => setState(() => _currentBanner = i),
          ),
          items: _banners.map((banner) {
            return Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(int.parse('FF${banner['color']}', radix: 16)),
                    Color(
                      int.parse('FF${banner['color']}', radix: 16),
                    ).withOpacity(0.7),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      banner['title']!,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      banner['subtitle']!,
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/products'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(AppConstants.primaryColor),
                        minimumSize: const Size(120, 40),
                      ),
                      child: const Text('تسوق الآن'),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        AnimatedSmoothIndicator(
          activeIndex: _currentBanner,
          count: _banners.length,
          effect: const WormEffect(
            dotWidth: 8,
            dotHeight: 8,
            activeDotColor: Color(AppConstants.primaryColor),
            dotColor: Color(0xFFDEE2E6),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ==================== تصنيفات سريعة ====================
  Widget _buildCategoryGrid() {
    final categories = [
      {'name': 'ملابس', 'icon': '👕'},
      {'name': 'أحذية', 'icon': '👟'},
      {'name': 'إكسسوارات', 'icon': '💍'},
      {'name': 'حقائب', 'icon': '👜'},
      {'name': 'عطور', 'icon': '🌹'},
      {'name': 'الكل', 'icon': '🛍️'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('التصنيفات', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              itemBuilder: (ctx, i) {
                final cat = categories[i];
                return GestureDetector(
                  onTap: () => context.go('/products?category=${cat['name']}'),
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(left: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          cat['icon']!,
                          style: const TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat['name']!,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ==================== منتجات مميزة ====================
  Widget _buildFeaturedProducts() {
    return Consumer<ProductsProvider>(
      builder: (ctx, provider, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'منتجات مميزة ⭐',
                    style: Theme.of(ctx).textTheme.headlineSmall,
                  ),
                  TextButton(
                    onPressed: () => ctx.go('/products'),
                    child: const Text('عرض الكل'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.isLoading)
                _buildShimmerGrid()
              else if (provider.featuredProducts.isEmpty)
                _buildEmptyState()
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _getCrossAxisCount(context),
                    childAspectRatio: 0.75,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: provider.featuredProducts.length > 4
                      ? 4
                      : provider.featuredProducts.length,
                  itemBuilder: (ctx, i) =>
                      ProductCard(product: provider.featuredProducts[i]),
                ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  // ==================== معلومات التوصيل ====================
  Widget _buildDeliveryInfo() {
    final features = [
      {'icon': '🚚', 'title': 'توصيل سريع', 'sub': 'خلال 3-5 أيام'},
      {'icon': '💳', 'title': 'دفع عند الاستلام', 'sub': 'بدون بطاقة'},
      {'icon': '🔄', 'title': 'إرجاع مجاني', 'sub': 'خلال 7 أيام'},
      {'icon': '🔒', 'title': 'أمان 100%', 'sub': 'شراء آمن'},
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      color: const Color(AppConstants.primaryColor).withOpacity(0.05),
      child: Column(
        children: [
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: features.length,
            itemBuilder: (ctx, i) {
              final f = features[i];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Text(f['icon']!, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            f['title']!,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            f['sub']!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==================== تقييمات ====================
  Widget _buildReviewsPreview() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'آراء زبائننا ❤️',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextButton(
                onPressed: () => context.go('/reviews'),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              itemBuilder: (ctx, i) {
                final reviews = [
                  {
                    'name': 'أحمد محمد',
                    'text': 'منتجات رائعة وجودة عالية، التوصيل كان سريع جداً',
                    'rating': '5',
                  },
                  {
                    'name': 'فاطمة علي',
                    'text': 'سعر مناسب وخدمة ممتازة، سأعود للشراء مجدداً',
                    'rating': '5',
                  },
                  {
                    'name': 'محمد سعيد',
                    'text': 'تجربة تسوق رائعة، أنصح الجميع',
                    'rating': '4',
                  },
                ];
                final review = reviews[i];
                return Container(
                  width: 250,
                  margin: const EdgeInsets.only(left: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: const Color(
                              AppConstants.primaryColor,
                            ),
                            radius: 18,
                            child: Text(
                              review['name']![0],
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              review['name']!,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          Row(
                            children: List.generate(
                              int.parse(review['rating']!),
                              (_) => const Icon(
                                Icons.star,
                                color: Color(AppConstants.accentColor),
                                size: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        review['text']!,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Text('🛍️', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              'لا توجد منتجات حالياً',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 4;
    if (width > 800) return 3;
    return 2;
  }
}
