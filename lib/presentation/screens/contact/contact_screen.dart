// lib/presentation/screens/contact/contact_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/store_app_bar.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StoreAppBar(title: 'تواصل معنا'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            // الشعار
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(AppConstants.primaryColor),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Text('🛍️', style: TextStyle(fontSize: 48)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              AppConstants.storeName,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              AppConstants.storeSlogan,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),

            // أزرار التواصل
            _ContactButton(
              icon: '💬',
              title: 'واتساب',
              sub: 'تواصل معنا مباشرة',
              color: const Color(0xFF25D366),
              onTap: () =>
                  _launchUrl('https://wa.me/${AppConstants.defaultWhatsapp}'),
            ),
            const SizedBox(height: 12),
            _ContactButton(
              icon: '📸',
              title: 'إنستغرام',
              sub: 'تابع أحدث منتجاتنا',
              color: const Color(0xFFE1306C),
              onTap: () => _launchUrl(AppConstants.defaultInstagram),
            ),

            const SizedBox(height: 32),

            // معلومات التوصيل
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات التوصيل',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(),
                    _infoRow(
                      context,
                      '🚚',
                      'مدة التوصيل',
                      '${AppConstants.deliveryDays} أيام عمل',
                    ),
                    _infoRow(
                      context,
                      '💰',
                      'رسوم التوصيل',
                      '${AppConstants.deliveryFee.toStringAsFixed(0)} ${AppConstants.currency}',
                    ),
                    _infoRow(
                      context,
                      '🗺️',
                      'التغطية',
                      'جميع ولايات الجزائر الـ 48',
                    ),
                    _infoRow(
                      context,
                      '💳',
                      'طريقة الدفع',
                      'الدفع عند الاستلام فقط',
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

  Widget _infoRow(BuildContext ctx, String icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(ctx).textTheme.bodySmall),
                Text(value, style: Theme.of(ctx).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _ContactButton extends StatelessWidget {
  final String icon, title, sub;
  final Color color;
  final VoidCallback onTap;

  const _ContactButton({
    required this.icon,
    required this.title,
    required this.sub,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Text(icon, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: color),
                  ),
                  Text(sub, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: color, size: 16),
          ],
        ),
      ),
    );
  }
}
