// lib/presentation/screens/reviews/reviews_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/review_model.dart';
import '../../../data/repositories/firebase_service.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/app_bottom_nav.dart';
import '../../widgets/store_app_bar.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> {
  final _service = FirebaseService();
  final _nameCtrl = TextEditingController();
  final _commentCtrl = TextEditingController();
  double _rating = 5;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: StoreAppBar(title: 'تقييمات الزبائن'),
      bottomNavigationBar: const AppBottomNav(currentIndex: 3),
      body: StreamBuilder<List<ReviewModel>>(
        stream: _service.getApprovedReviewsStream(),
        builder: (ctx, snap) {
          final reviews = snap.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildAddReview(),
              const SizedBox(height: 24),
              Text(
                '${reviews.length} تقييم',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              if (snap.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else
                ...reviews.map((r) => _ReviewCard(review: r)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAddReview() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('أضف تقييمك', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              itemBuilder: (_, __) => const Icon(
                Icons.star,
                color: Color(AppConstants.accentColor),
              ),
              onRatingUpdate: (r) => setState(() => _rating = r),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسمك *',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _commentCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'تعليقك *',
                prefixIcon: Icon(Icons.comment_outlined),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReview,
              child: Text(_isSubmitting ? 'جاري الإرسال...' : 'إرسال التقييم'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitReview() async {
    if (_nameCtrl.text.isEmpty || _commentCtrl.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('الرجاء ملء جميع الحقول')));
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await _service.addReview(
        ReviewModel(
          id: const Uuid().v4(),
          customerName: _nameCtrl.text.trim(),
          rating: _rating,
          comment: _commentCtrl.text.trim(),
          createdAt: DateTime.now(),
          isApproved: false,
        ),
      );
      _nameCtrl.clear();
      _commentCtrl.clear();
      setState(() => _rating = 5);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('شكراً! سيتم مراجعة تقييمك ونشره قريباً'),
          backgroundColor: Color(AppConstants.successColor),
        ),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewModel review;
  const _ReviewCard({required this.review});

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
                Text(
                  '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.comment, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
