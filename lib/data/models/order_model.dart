// lib/data/models/order_model.dart

import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'order_model.g.dart';

@HiveType(typeId: 1)
class CartItem extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  String productImage;

  @HiveField(3)
  double price;

  @HiveField(4)
  String selectedSize;

  @HiveField(5)
  String selectedColor;

  @HiveField(6)
  int quantity;

  CartItem({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.selectedSize,
    required this.selectedColor,
    required this.quantity,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toMap() => {
    'productId': productId,
    'productName': productName,
    'productImage': productImage,
    'price': price,
    'selectedSize': selectedSize,
    'selectedColor': selectedColor,
    'quantity': quantity,
  };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
    productId: map['productId'] ?? '',
    productName: map['productName'] ?? '',
    productImage: map['productImage'] ?? '',
    price: (map['price'] ?? 0).toDouble(),
    selectedSize: map['selectedSize'] ?? '',
    selectedColor: map['selectedColor'] ?? '',
    quantity: map['quantity'] ?? 1,
  );

  CartItem copyWith({int? quantity}) => CartItem(
    productId: productId,
    productName: productName,
    productImage: productImage,
    price: price,
    selectedSize: selectedSize,
    selectedColor: selectedColor,
    quantity: quantity ?? this.quantity,
  );
}

@HiveType(typeId: 2)
class OrderModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String customerName;

  @HiveField(2)
  String customerPhone;

  @HiveField(3)
  String wilaya;

  @HiveField(4)
  String address;

  @HiveField(5)
  List<CartItem> items;

  @HiveField(6)
  double totalAmount;

  @HiveField(7)
  String status;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  String? notes;

  @HiveField(10)
  double deliveryFee;

  @HiveField(11)
  String? adminNotes;

  OrderModel({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.wilaya,
    required this.address,
    required this.items,
    required this.totalAmount,
    this.status = 'pending',
    required this.createdAt,
    this.notes,
    this.deliveryFee = 500,
    this.adminNotes,
  });

  double get subtotal => items.fold(0, (sum, item) => sum + item.totalPrice);
  double get grandTotal => subtotal + deliveryFee;
  int get itemsCount => items.fold(0, (sum, item) => sum + item.quantity);

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      wilaya: data['wilaya'] ?? '',
      address: data['address'] ?? '',
      items:
          (data['items'] as List<dynamic>?)
              ?.map((item) => CartItem.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: data['notes'],
      deliveryFee: (data['deliveryFee'] ?? 500).toDouble(),
      adminNotes: data['adminNotes'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'customerName': customerName,
    'customerPhone': customerPhone,
    'wilaya': wilaya,
    'address': address,
    'items': items.map((item) => item.toMap()).toList(),
    'totalAmount': totalAmount,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
    'notes': notes,
    'deliveryFee': deliveryFee,
    'adminNotes': adminNotes,
  };

  OrderModel copyWith({String? status, String? adminNotes}) => OrderModel(
    id: id,
    customerName: customerName,
    customerPhone: customerPhone,
    wilaya: wilaya,
    address: address,
    items: items,
    totalAmount: totalAmount,
    status: status ?? this.status,
    createdAt: createdAt,
    notes: notes,
    deliveryFee: deliveryFee,
    adminNotes: adminNotes ?? this.adminNotes,
  );
}
