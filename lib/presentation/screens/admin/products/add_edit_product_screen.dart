// lib/presentation/screens/admin/products/add_edit_product_screen.dart

import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:image_picker_web/image_picker_web.dart';
import 'package:uuid/uuid.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/repositories/products_provider.dart';
import '../../../../core/constants/app_constants.dart';

class AddEditProductScreen extends StatefulWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _stockCtrl = TextEditingController(text: '100');

  String _category = 'ملابس';
  bool _isFeatured = false;
  bool _isActive = true;
  bool _isLoading = false;
  bool _isEditMode = false;

  List<String> _sizes = [];
  List<String> _colors = [];
  String _existingImageUrl = '';
  Uint8List? _imageBytes;
  String? _imageFileName;
  ProductModel? _existingProduct;

  @override
  void initState() {
    super.initState();
    if (widget.productId != null) {
      _isEditMode = true;
      _loadProductData();
    }
  }

  void _loadProductData() {
    final provider = context.read<ProductsProvider>();
    final product = provider.allProducts
        .where((p) => p.id == widget.productId)
        .firstOrNull;

    if (product != null) {
      setState(() {
        _existingProduct = product;
        _nameCtrl.text = product.name;
        _descCtrl.text = product.description;
        _priceCtrl.text = product.price.toString();
        _discountCtrl.text = product.discountPrice?.toString() ?? '';
        _stockCtrl.text = product.stockQuantity.toString();
        _category = product.category;
        _isFeatured = product.isFeatured;
        _isActive = product.isActive;
        _sizes = List.from(product.sizes);
        _colors = List.from(product.colors);
        _existingImageUrl = product.imageUrl;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: Text(_isEditMode ? 'تعديل المنتج' : 'إضافة منتج'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildImageSection(),
                  const SizedBox(height: 20),
                  _buildBasicInfoCard(),
                  const SizedBox(height: 16),
                  _buildPricingCard(),
                  const SizedBox(height: 16),
                  _buildSizesCard(),
                  const SizedBox(height: 16),
                  _buildColorsCard(),
                  const SizedBox(height: 16),
                  _buildOptionsCard(),
                  const SizedBox(height: 24),
                  _buildSubmitButton(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== صورة المنتج ====================
  Widget _buildImageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('صورة المنتج', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FA),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(AppConstants.primaryColor),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
                child: _imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                      )
                    : _existingImageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          _existingImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _uploadPrompt(),
                        ),
                      )
                    : _uploadPrompt(),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.upload_file),
                label: const Text('اختر صورة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _uploadPrompt() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(
          Icons.add_photo_alternate_outlined,
          size: 48,
          color: Color(AppConstants.textLight),
        ),
        const SizedBox(height: 8),
        Text(
          'انقر لرفع صورة المنتج',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: const Color(AppConstants.textLight),
          ),
        ),
      ],
    );
  }

  // ==================== المعلومات الأساسية ====================
  Widget _buildBasicInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'المعلومات الأساسية',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج *',
                prefixIcon: Icon(Icons.shopping_bag_outlined),
              ),
              validator: (v) =>
                  (v?.isEmpty ?? true) ? 'اسم المنتج مطلوب' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'وصف المنتج *',
                prefixIcon: Icon(Icons.description_outlined),
              ),
              validator: (v) => (v?.isEmpty ?? true) ? 'الوصف مطلوب' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(
                labelText: 'التصنيف',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: AppConstants.categories
                  .where((c) => c != 'الكل')
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== التسعير ====================
  Widget _buildPricingCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التسعير والمخزون',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'السعر *',
                      prefixIcon: const Icon(Icons.attach_money),
                      suffix: Text(AppConstants.currency),
                    ),
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'السعر مطلوب';
                      if (double.tryParse(v!) == null) return 'رقم غير صحيح';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _discountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'سعر الخصم (اختياري)',
                      prefixIcon: const Icon(Icons.discount_outlined),
                      suffix: Text(AppConstants.currency),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stockCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الكمية في المخزون',
                prefixIcon: Icon(Icons.inventory_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== المقاسات ====================
  Widget _buildSizesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('المقاسات', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: _addCustomSize,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('إضافة'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...AppConstants.defaultSizes.map((size) {
                  final isSelected = _sizes.contains(size);
                  return FilterChip(
                    label: Text(size),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected)
                          _sizes.add(size);
                        else
                          _sizes.remove(size);
                      });
                    },
                    selectedColor: const Color(AppConstants.primaryColor),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : null,
                    ),
                  );
                }),
                ..._sizes
                    .where((s) => !AppConstants.defaultSizes.contains(s))
                    .map(
                      (size) => Chip(
                        label: Text(size),
                        onDeleted: () => setState(() => _sizes.remove(size)),
                      ),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== الألوان ====================
  Widget _buildColorsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('الألوان', style: Theme.of(context).textTheme.titleLarge),
                TextButton.icon(
                  onPressed: _addCustomColor,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('إضافة'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.defaultColors.entries.map((entry) {
                final isSelected = _colors.contains(entry.key);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected)
                        _colors.remove(entry.key);
                      else
                        _colors.add(entry.key);
                    });
                  },
                  child: Tooltip(
                    message: entry.key,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Color(entry.value),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? const Color(AppConstants.primaryColor)
                              : Colors.grey.shade300,
                          width: isSelected ? 3 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: Color(entry.value).withOpacity(0.5),
                                  blurRadius: 6,
                                ),
                              ]
                            : null,
                      ),
                      child: isSelected
                          ? Icon(
                              Icons.check,
                              color: entry.value == 0xFFFFFFFF
                                  ? Colors.black
                                  : Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== خيارات ====================
  Widget _buildOptionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'خيارات إضافية',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SwitchListTile(
              title: const Text('منتج مميز ⭐'),
              subtitle: const Text('سيظهر في الصفحة الرئيسية'),
              value: _isFeatured,
              onChanged: (v) => setState(() => _isFeatured = v),
              activeColor: const Color(AppConstants.primaryColor),
            ),
            SwitchListTile(
              title: const Text('نشط'),
              subtitle: const Text('سيظهر للزبائن'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              activeColor: const Color(AppConstants.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : _saveProduct,
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(_isEditMode ? Icons.save : Icons.add),
      label: Text(
        _isLoading
            ? 'جاري الحفظ...'
            : _isEditMode
            ? 'حفظ التعديلات'
            : 'إضافة المنتج',
      ),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
      ),
    );
  }

  // ==================== وظائف ====================
  Future<void> _pickImage() async {
    final file = await ImagePickerWeb.getImageInfo();

    if (file != null) {
      setState(() {
        _imageBytes = file.data;
        _imageFileName = file.fileName ?? 'product.jpg';
      });
    }
  }

  void _addCustomSize() {
    showDialog(
      context: context,
      builder: (_) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('إضافة مقاس'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'مثال: 42, 44, 46'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (ctrl.text.isNotEmpty && !_sizes.contains(ctrl.text)) {
                  setState(() => _sizes.add(ctrl.text.trim()));
                }
                Navigator.pop(context);
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  void _addCustomColor() {
    showDialog(
      context: context,
      builder: (_) {
        final ctrl = TextEditingController();
        return AlertDialog(
          title: const Text('إضافة لون'),
          content: TextField(
            controller: ctrl,
            decoration: const InputDecoration(hintText: 'مثال: برتقالي'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (ctrl.text.isNotEmpty && !_colors.contains(ctrl.text)) {
                  setState(() => _colors.add(ctrl.text.trim()));
                }
                Navigator.pop(context);
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final provider = context.read<ProductsProvider>();

    try {
      String imageUrl = _existingImageUrl;

      // رفع الصورة الجديدة
      if (_imageBytes != null && _imageFileName != null) {
        imageUrl = await provider.uploadImage(_imageBytes!, _imageFileName!);
      }

      final product = ProductModel(
        id: _isEditMode ? widget.productId! : const Uuid().v4(),
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text),
        imageUrl: imageUrl,
        sizes: _sizes,
        colors: _colors,
        category: _category,
        isFeatured: _isFeatured,
        stockQuantity: int.tryParse(_stockCtrl.text) ?? 100,
        discountPrice: _discountCtrl.text.isNotEmpty
            ? double.tryParse(_discountCtrl.text)
            : null,
        isActive: _isActive,
        createdAt: _existingProduct?.createdAt ?? DateTime.now(),
        rating: _existingProduct?.rating ?? 0,
        reviewCount: _existingProduct?.reviewCount ?? 0,
      );

      if (_isEditMode) {
        await provider.updateProduct(product);
      } else {
        await provider.addProduct(product);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode ? 'تم تحديث المنتج بنجاح ✓' : 'تم إضافة المنتج بنجاح ✓',
          ),
          backgroundColor: const Color(AppConstants.successColor),
        ),
      );
      context.go('/admin/products');
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: const Color(AppConstants.errorColor),
        ),
      );
    }
  }
}
