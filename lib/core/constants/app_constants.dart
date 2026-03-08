// lib/core/constants/app_constants.dart

class AppConstants {
  // ألوان التطبيق
  static const int primaryColor = 0xFF2A9D8F;
  static const int secondaryColor = 0xFF264653;
  static const int accentColor = 0xFFE9C46A;
  static const int backgroundColor = 0xFFF8F9FA;
  static const int textDark = 0xFF212529;
  static const int textLight = 0xFF6C757D;
  static const int errorColor = 0xFFE76F51;
  static const int successColor = 0xFF57CC99;
  static const int cardColor = 0xFFFFFFFF;

  // معلومات المتجر
  static const String storeName = 'متجري';
  static const String storeSlogan = 'الأفضل بأحسن الأسعار';
  static const String defaultWhatsapp = '213XXXXXXXXX';
  static const String defaultInstagram = 'https://instagram.com/متجري';

  // التوصيل
  static const int deliveryDays = 3;
  static const double deliveryFee = 500;
  static const String currency = 'دج';

  // Firebase Collections
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String reviewsCollection = 'reviews';
  static const String settingsCollection = 'settings';
  static const String settingsDocId = 'store_settings';

  // Hive Boxes
  static const String cartBox = 'cart_box';
  static const String settingsBox = 'settings_box';
  static const String productsBox = 'products_box';
  static const String ordersBox = 'orders_box';

  // Admin
  static const String adminUsername = 'admin';
  static const String adminPassword = 'admin123';

  // التصنيفات
  static const List<String> categories = [
    'الكل',
    'ملابس',
    'أحذية',
    'إكسسوارات',
    'حقائب',
    'عطور',
  ];

  // المقاسات الافتراضية
  static const List<String> defaultSizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

  // الألوان الافتراضية
  static const Map<String, int> defaultColors = {
    'أسود': 0xFF000000,
    'أبيض': 0xFFFFFFFF,
    'أحمر': 0xFFE63946,
    'أزرق': 0xFF457B9D,
    'أخضر': 0xFF2A9D8F,
    'أصفر': 0xFFE9C46A,
    'بني': 0xFF8B4513,
    'رمادي': 0xFF6C757D,
    'وردي': 0xFFFFB3C6,
    'بنفسجي': 0xFF9B5DE5,
  };

  // 48 ولاية جزائرية
  static const List<String> algerianWilayas = [
    'أدرار',
    'الشلف',
    'الأغواط',
    'أم البواقي',
    'باتنة',
    'بجاية',
    'بسكرة',
    'بشار',
    'البليدة',
    'البويرة',
    'تمنراست',
    'تبسة',
    'تلمسان',
    'تيارت',
    'تيزي وزو',
    'الجزائر',
    'الجلفة',
    'جيجل',
    'سطيف',
    'سعيدة',
    'سكيكدة',
    'سيدي بلعباس',
    'عنابة',
    'قالمة',
    'قسنطينة',
    'المدية',
    'مستغانم',
    'المسيلة',
    'معسكر',
    'ورقلة',
    'وهران',
    'البيض',
    'إليزي',
    'برج بوعريريج',
    'بومرداس',
    'الطارف',
    'تيندوف',
    'تيسمسيلت',
    'الوادي',
    'خنشلة',
    'سوق أهراس',
    'تيبازة',
    'ميلة',
    'عين الدفلى',
    'النعامة',
    'عين تموشنت',
    'غرداية',
    'غليزان',
  ];

  // حالات الطلب
  static const Map<String, String> orderStatuses = {
    'pending': 'معلق',
    'confirmed': 'مؤكد',
    'processing': 'قيد المعالجة',
    'shipped': 'تم الشحن',
    'delivered': 'تم التسليم',
    'cancelled': 'ملغى',
  };

  static const Map<String, int> orderStatusColors = {
    'pending': 0xFFE9C46A,
    'confirmed': 0xFF57CC99,
    'processing': 0xFF457B9D,
    'shipped': 0xFF2A9D8F,
    'delivered': 0xFF264653,
    'cancelled': 0xFFE63946,
  };

  // Storage paths
  static const String productsStoragePath = 'products/images';

  // UI
  static const double borderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  static const double pagePadding = 16.0;
}
