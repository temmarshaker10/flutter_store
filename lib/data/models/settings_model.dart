// lib/data/models/settings_model.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class StoreSettings {
  String storeName;
  String storeSlogan;
  String whatsappNumber;
  String instagramUrl;
  int deliveryDays;
  double deliveryFee;
  String currency;
  String storeEmail;
  String storeAddress;
  bool isStoreOpen;
  String? logoUrl;
  String? bannerUrl;

  StoreSettings({
    required this.storeName,
    required this.storeSlogan,
    required this.whatsappNumber,
    required this.instagramUrl,
    required this.deliveryDays,
    required this.deliveryFee,
    this.currency = 'دج',
    this.storeEmail = '',
    this.storeAddress = '',
    this.isStoreOpen = true,
    this.logoUrl,
    this.bannerUrl,
  });

  factory StoreSettings.defaultSettings() => StoreSettings(
    storeName: 'متجري',
    storeSlogan: 'الأفضل بأحسن الأسعار',
    whatsappNumber: '213XXXXXXXXX',
    instagramUrl: 'https://instagram.com/متجري',
    deliveryDays: 3,
    deliveryFee: 500,
  );

  factory StoreSettings.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StoreSettings(
      storeName: data['storeName'] ?? 'متجري',
      storeSlogan: data['storeSlogan'] ?? '',
      whatsappNumber: data['whatsappNumber'] ?? '',
      instagramUrl: data['instagramUrl'] ?? '',
      deliveryDays: data['deliveryDays'] ?? 3,
      deliveryFee: (data['deliveryFee'] ?? 500).toDouble(),
      currency: data['currency'] ?? 'دج',
      storeEmail: data['storeEmail'] ?? '',
      storeAddress: data['storeAddress'] ?? '',
      isStoreOpen: data['isStoreOpen'] ?? true,
      logoUrl: data['logoUrl'],
      bannerUrl: data['bannerUrl'],
    );
  }

  Map<String, dynamic> toFirestore() => {
    'storeName': storeName,
    'storeSlogan': storeSlogan,
    'whatsappNumber': whatsappNumber,
    'instagramUrl': instagramUrl,
    'deliveryDays': deliveryDays,
    'deliveryFee': deliveryFee,
    'currency': currency,
    'storeEmail': storeEmail,
    'storeAddress': storeAddress,
    'isStoreOpen': isStoreOpen,
    'logoUrl': logoUrl,
    'bannerUrl': bannerUrl,
  };

  StoreSettings copyWith({
    String? storeName,
    String? storeSlogan,
    String? whatsappNumber,
    String? instagramUrl,
    int? deliveryDays,
    double? deliveryFee,
    String? currency,
    String? storeEmail,
    String? storeAddress,
    bool? isStoreOpen,
    String? logoUrl,
    String? bannerUrl,
  }) => StoreSettings(
    storeName: storeName ?? this.storeName,
    storeSlogan: storeSlogan ?? this.storeSlogan,
    whatsappNumber: whatsappNumber ?? this.whatsappNumber,
    instagramUrl: instagramUrl ?? this.instagramUrl,
    deliveryDays: deliveryDays ?? this.deliveryDays,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    currency: currency ?? this.currency,
    storeEmail: storeEmail ?? this.storeEmail,
    storeAddress: storeAddress ?? this.storeAddress,
    isStoreOpen: isStoreOpen ?? this.isStoreOpen,
    logoUrl: logoUrl ?? this.logoUrl,
    bannerUrl: bannerUrl ?? this.bannerUrl,
  );
}
