// lib/data/models/review_model.dart

import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'review_model.g.dart';

@HiveType(typeId: 3)
class ReviewModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String customerName;

  @HiveField(2)
  double rating;

  @HiveField(3)
  String comment;

  @HiveField(4)
  String? productId;

  @HiveField(5)
  String? productName;

  @HiveField(6)
  bool isApproved;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  String? customerPhone;

  ReviewModel({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    this.productId,
    this.productName,
    this.isApproved = false,
    required this.createdAt,
    this.customerPhone,
  });

  factory ReviewModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ReviewModel(
      id: doc.id,
      customerName: data['customerName'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      comment: data['comment'] ?? '',
      productId: data['productId'],
      productName: data['productName'],
      isApproved: data['isApproved'] ?? false,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      customerPhone: data['customerPhone'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'customerName': customerName,
    'rating': rating,
    'comment': comment,
    'productId': productId,
    'productName': productName,
    'isApproved': isApproved,
    'createdAt': Timestamp.fromDate(createdAt),
    'customerPhone': customerPhone,
  };

  ReviewModel copyWith({bool? isApproved}) => ReviewModel(
    id: id,
    customerName: customerName,
    rating: rating,
    comment: comment,
    productId: productId,
    productName: productName,
    isApproved: isApproved ?? this.isApproved,
    createdAt: createdAt,
    customerPhone: customerPhone,
  );
}
