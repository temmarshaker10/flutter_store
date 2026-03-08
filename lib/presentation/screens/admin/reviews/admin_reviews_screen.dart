// lib/presentation/screens/admin/reviews/admin_reviews_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../../data/repositories/firebase_service.dart';
import '../../../../data/models/review_model.dart';
import '../../../../core/constants/app_constants.dart';

class AdminReviewsScreen extends StatelessWidget {
  const AdminReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirebaseService();

    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('إدارة التقييمات'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
      ),
      body: StreamBuilder<List<ReviewModel>>(
        stream: service.getAllReviewsStream(),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final reviews = snap.data ?? [];
          if (reviews.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('⭐', style: TextStyle(fontSize: 48)),
                  SizedBox(height: 8),
                  Text('لا توجد تقييمات'),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: reviews.length,
            itemBuilder: (_, i) =>
                _ReviewAdminCard(review: reviews[i], service: service),
          );
        },
      ),
    );
  }
}

class _ReviewAdminCard extends StatelessWidget {
  final ReviewModel review;
  final FirebaseService service;
  const _ReviewAdminCard({required this.review, required this.service});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(AppConstants.primaryColor),
                  child: Text(
                    review.customerName[0],
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.customerName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      RatingBarIndicator(
                        rating: review.rating,
                        itemBuilder: (_, __) => const Icon(
                          Icons.star,
                          color: Color(AppConstants.accentColor),
                        ),
                        itemSize: 16,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: review.isApproved
                        ? const Color(
                            AppConstants.successColor,
                          ).withOpacity(0.15)
                        : const Color(
                            AppConstants.accentColor,
                          ).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    review.isApproved ? 'منشور' : 'معلق',
                    style: TextStyle(
                      fontSize: 11,
                      color: review.isApproved
                          ? const Color(AppConstants.successColor)
                          : const Color(AppConstants.accentColor),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.comment, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        service.approveReview(review.id, !review.isApproved),
                    icon: Icon(
                      review.isApproved ? Icons.visibility_off : Icons.check,
                      size: 16,
                    ),
                    label: Text(review.isApproved ? 'إخفاء' : 'نشر'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 34),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(AppConstants.errorColor),
                  ),
                  onPressed: () => service.deleteReview(review.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
