// lib/data/repositories/firebase_service.dart

import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/settings_model.dart';
import '../../core/constants/app_constants.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  // ==================== PRODUCTS ====================

  Stream<List<ProductModel>> getProductsStream() {
    return _db
        .collection(AppConstants.productsCollection)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ProductModel.fromFirestore).toList());
  }

  Stream<List<ProductModel>> getFeaturedProductsStream() {
    return _db
        .collection(AppConstants.productsCollection)
        .where('isFeatured', isEqualTo: true)
        .where('isActive', isEqualTo: true)
        .limit(8)
        .snapshots()
        .map((snap) => snap.docs.map(ProductModel.fromFirestore).toList());
  }

  Stream<List<ProductModel>> getProductsByCategory(String category) {
    if (category == 'الكل') return getProductsStream();
    return _db
        .collection(AppConstants.productsCollection)
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.docs.map(ProductModel.fromFirestore).toList());
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db
        .collection(AppConstants.productsCollection)
        .doc(id)
        .get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc);
  }

  Future<String> addProduct(ProductModel product) async {
    final docRef = await _db
        .collection(AppConstants.productsCollection)
        .add(product.toFirestore());
    return docRef.id;
  }

  Future<void> updateProduct(ProductModel product) async {
    await _db
        .collection(AppConstants.productsCollection)
        .doc(product.id)
        .update(product.toFirestore());
  }

  Future<void> deleteProduct(String productId) async {
    await _db.collection(AppConstants.productsCollection).doc(productId).update(
      {'isActive': false},
    );
  }

  Future<void> updateProductRating(
    String productId,
    double rating,
    int count,
  ) async {
    await _db.collection(AppConstants.productsCollection).doc(productId).update(
      {'rating': rating, 'reviewCount': count},
    );
  }

  // ==================== IMAGE UPLOAD ====================

  Future<String> uploadProductImage(
    Uint8List imageBytes,
    String fileName,
  ) async {
    final ref = _storage
        .ref()
        .child(AppConstants.productsStoragePath)
        .child('${_uuid.v4()}_$fileName');
    final uploadTask = await ref.putData(
      imageBytes,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return await uploadTask.ref.getDownloadURL();
  }

  Future<void> deleteProductImage(String imageUrl) async {
    try {
      await _storage.refFromURL(imageUrl).delete();
    } catch (_) {}
  }

  // ==================== ORDERS ====================

  Stream<List<OrderModel>> getOrdersStream() {
    return _db
        .collection(AppConstants.ordersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(OrderModel.fromFirestore).toList());
  }

  Future<String> createOrder(OrderModel order) async {
    final docRef = await _db
        .collection(AppConstants.ordersCollection)
        .add(order.toFirestore());
    return docRef.id;
  }

  Future<void> updateOrderStatus(
    String orderId,
    String status, {
    String? adminNotes,
  }) async {
    final data = <String, dynamic>{'status': status};
    if (adminNotes != null) data['adminNotes'] = adminNotes;
    await _db
        .collection(AppConstants.ordersCollection)
        .doc(orderId)
        .update(data);
  }

  Future<Map<String, dynamic>> getOrderStats() async {
    final ordersSnap = await _db
        .collection(AppConstants.ordersCollection)
        .get();
    final orders = ordersSnap.docs.map(OrderModel.fromFirestore).toList();
    double totalRevenue = 0;
    int deliveredCount = 0;
    final Map<String, int> productSales = {};

    for (final order in orders) {
      if (order.status == 'delivered') {
        totalRevenue += order.grandTotal;
        deliveredCount++;
      }
      for (final item in order.items) {
        productSales[item.productId] =
            (productSales[item.productId] ?? 0) + item.quantity;
      }
    }

    return {
      'totalOrders': orders.length,
      'deliveredOrders': deliveredCount,
      'totalRevenue': totalRevenue,
      'productSales': productSales,
      'pendingOrders': orders.where((o) => o.status == 'pending').length,
    };
  }

  // ==================== REVIEWS ====================

  Stream<List<ReviewModel>> getApprovedReviewsStream() {
    return _db
        .collection(AppConstants.reviewsCollection)
        .where('isApproved', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReviewModel.fromFirestore).toList());
  }

  Stream<List<ReviewModel>> getAllReviewsStream() {
    return _db
        .collection(AppConstants.reviewsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(ReviewModel.fromFirestore).toList());
  }

  Future<void> addReview(ReviewModel review) async {
    await _db
        .collection(AppConstants.reviewsCollection)
        .add(review.toFirestore());
  }

  Future<void> approveReview(String reviewId, bool isApproved) async {
    await _db.collection(AppConstants.reviewsCollection).doc(reviewId).update({
      'isApproved': isApproved,
    });
  }

  Future<void> deleteReview(String reviewId) async {
    await _db.collection(AppConstants.reviewsCollection).doc(reviewId).delete();
  }

  // ==================== SETTINGS ====================

  Future<StoreSettings> getSettings() async {
    try {
      final doc = await _db
          .collection(AppConstants.settingsCollection)
          .doc(AppConstants.settingsDocId)
          .get();
      if (!doc.exists) return StoreSettings.defaultSettings();
      return StoreSettings.fromFirestore(doc);
    } catch (_) {
      return StoreSettings.defaultSettings();
    }
  }

  Future<void> saveSettings(StoreSettings settings) async {
    await _db
        .collection(AppConstants.settingsCollection)
        .doc(AppConstants.settingsDocId)
        .set(settings.toFirestore());
  }

  // ==================== SEARCH ====================

  Future<List<ProductModel>> searchProducts(String query) async {
    final snap = await _db
        .collection(AppConstants.productsCollection)
        .where('isActive', isEqualTo: true)
        .get();
    final all = snap.docs.map(ProductModel.fromFirestore).toList();
    final q = query.toLowerCase();
    return all.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q);
    }).toList();
  }
}
