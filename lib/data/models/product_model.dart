// lib/data/models/product_model.dart

import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  double price;

  @HiveField(4)
  String imageUrl;

  @HiveField(5)
  List<String> sizes;

  @HiveField(6)
  List<String> colors;

  @HiveField(7)
  String category;

  @HiveField(8)
  bool isFeatured;

  @HiveField(9)
  int stockQuantity;

  @HiveField(10)
  double rating;

  @HiveField(11)
  int reviewCount;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  List<String> additionalImages;

  @HiveField(14)
  double? discountPrice;

  @HiveField(15)
  bool isActive;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.sizes,
    required this.colors,
    required this.category,
    this.isFeatured = false,
    this.stockQuantity = 100,
    this.rating = 0.0,
    this.reviewCount = 0,
    required this.createdAt,
    this.additionalImages = const [],
    this.discountPrice,
    this.isActive = true,
  });

  // تحويل من Firestore
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      category: data['category'] ?? 'ملابس',
      isFeatured: data['isFeatured'] ?? false,
      stockQuantity: data['stockQuantity'] ?? 100,
      rating: (data['rating'] ?? 0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      additionalImages: List<String>.from(data['additionalImages'] ?? []),
      discountPrice: data['discountPrice'] != null
          ? (data['discountPrice']).toDouble()
          : null,
      isActive: data['isActive'] ?? true,
    );
  }

  // تحويل إلى Map للحفظ في Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'sizes': sizes,
      'colors': colors,
      'category': category,
      'isFeatured': isFeatured,
      'stockQuantity': stockQuantity,
      'rating': rating,
      'reviewCount': reviewCount,
      'createdAt': Timestamp.fromDate(createdAt),
      'additionalImages': additionalImages,
      'discountPrice': discountPrice,
      'isActive': isActive,
    };
  }

  // نسخة معدلة
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    List<String>? sizes,
    List<String>? colors,
    String? category,
    bool? isFeatured,
    int? stockQuantity,
    double? rating,
    int? reviewCount,
    DateTime? createdAt,
    List<String>? additionalImages,
    double? discountPrice,
    bool? isActive,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      category: category ?? this.category,
      isFeatured: isFeatured ?? this.isFeatured,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      createdAt: createdAt ?? this.createdAt,
      additionalImages: additionalImages ?? this.additionalImages,
      discountPrice: discountPrice ?? this.discountPrice,
      isActive: isActive ?? this.isActive,
    );
  }

  // السعر بعد الخصم
  double get finalPrice => discountPrice ?? price;

  // هل يوجد خصم
  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  // نسبة الخصم
  double get discountPercentage {
    if (!hasDiscount) return 0;
    return ((price - discountPrice!) / price * 100).roundToDouble();
  }

  @override
  String toString() => 'ProductModel(id: $id, name: $name, price: $price)';
}
