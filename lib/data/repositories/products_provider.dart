// lib/data/repositories/products_provider.dart

import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import 'firebase_service.dart';

class ProductsProvider extends ChangeNotifier {
  final FirebaseService _service = FirebaseService();

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<ProductModel> _featuredProducts = [];
  String _selectedCategory = 'الكل';
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;

  List<ProductModel> get allProducts => _allProducts;
  List<ProductModel> get filteredProducts => _filteredProducts;
  List<ProductModel> get featuredProducts => _featuredProducts;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void initStreams() {
    _service.getProductsStream().listen(
      (products) {
        _allProducts = products;
        _filteredProducts = products;
        _applyFilters();
        _isLoading = false;
        notifyListeners();
      },
      onError: (e) {
        _error = e.toString();
        _isLoading = false;
        notifyListeners();
      },
    );

    _service.getFeaturedProductsStream().listen((featured) {
      _featuredProducts = featured;
      notifyListeners();
    });
  }

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void _applyFilters() {
    var products = _allProducts;

    // تصفية حسب التصنيف
    if (_selectedCategory != 'الكل') {
      products = products
          .where((p) => p.category == _selectedCategory)
          .toList();
    }

    // بحث ذكي
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      products = products.where((p) {
        final nameScore = p.name.toLowerCase().contains(q) ? 3 : 0;
        final descScore = p.description.toLowerCase().contains(q) ? 1 : 0;
        final catScore = p.category.toLowerCase().contains(q) ? 2 : 0;
        return (nameScore + descScore + catScore) > 0;
      }).toList();

      // ترتيب حسب الأهمية
      products.sort((a, b) {
        final q2 = _searchQuery.toLowerCase();
        int scoreA =
            (a.name.toLowerCase().contains(q2) ? 3 : 0) +
            (a.category.toLowerCase().contains(q2) ? 2 : 0);
        int scoreB =
            (b.name.toLowerCase().contains(q2) ? 3 : 0) +
            (b.category.toLowerCase().contains(q2) ? 2 : 0);
        return scoreB.compareTo(scoreA);
      });
    }

    _filteredProducts = products;
  }

  Future<void> addProduct(ProductModel product) async {
    await _service.addProduct(product);
  }

  Future<void> updateProduct(ProductModel product) async {
    await _service.updateProduct(product);
  }

  Future<void> deleteProduct(String id) async {
    await _service.deleteProduct(id);
  }

  Future<String> uploadImage(dynamic imageBytes, String fileName) async {
    return await _service.uploadProductImage(imageBytes, fileName);
  }
}
