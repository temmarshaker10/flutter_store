// lib/presentation/screens/checkout/checkout_screen.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/cart_provider.dart';
import '../../../data/repositories/orders_provider.dart';
import '../../../core/constants/app_constants.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String? _selectedWilaya;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/cart'));
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('معلومات الزبون'),
              _buildNameField(),
              const SizedBox(height: 12),
              _buildPhoneField(),
              const SizedBox(height: 24),
              _buildSectionTitle('معلومات التوصيل'),
              _buildWilayaDropdown(),
              const SizedBox(height: 12),
              _buildAddressField(),
              const SizedBox(height: 12),
              _buildNotesField(),
              const SizedBox(height: 24),
              _buildOrderSummary(cart),
              const SizedBox(height: 24),
              _buildDeliveryNote(),
              const SizedBox(height: 16),
              _buildSubmitButton(cart),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(AppConstants.primaryColor),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameCtrl,
      decoration: const InputDecoration(
        labelText: 'الاسم الكامل *',
        prefixIcon: Icon(Icons.person_outline),
      ),
      validator: (v) => (v?.isEmpty ?? true) ? 'الاسم مطلوب' : null,
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneCtrl,
      keyboardType: TextInputType.phone,
      decoration: const InputDecoration(
        labelText: 'رقم الهاتف *',
        prefixIcon: Icon(Icons.phone_outlined),
        hintText: '0XXXXXXXXX',
      ),
      validator: (v) {
        if (v?.isEmpty ?? true) return 'رقم الهاتف مطلوب';
        if (v!.length < 10) return 'رقم الهاتف غير صحيح';
        return null;
      },
    );
  }

  Widget _buildWilayaDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedWilaya,
      decoration: const InputDecoration(
        labelText: 'الولاية *',
        prefixIcon: Icon(Icons.location_on_outlined),
      ),
      items: AppConstants.algerianWilayas
          .map((w) => DropdownMenuItem(value: w, child: Text(w)))
          .toList(),
      onChanged: (v) => setState(() => _selectedWilaya = v),
      validator: (v) => v == null ? 'الرجاء اختيار الولاية' : null,
    );
  }

  Widget _buildAddressField() {
    return TextFormField(
      controller: _addressCtrl,
      maxLines: 2,
      decoration: const InputDecoration(
        labelText: 'العنوان التفصيلي *',
        prefixIcon: Icon(Icons.home_outlined),
        hintText: 'الحي، الشارع، رقم البناية...',
      ),
      validator: (v) => (v?.isEmpty ?? true) ? 'العنوان مطلوب' : null,
    );
  }

  Widget _buildNotesField() {
    return TextFormField(
      controller: _notesCtrl,
      maxLines: 2,
      decoration: const InputDecoration(
        labelText: 'ملاحظات (اختياري)',
        prefixIcon: Icon(Icons.note_outlined),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cart) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ملخص الطلب', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            ...cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${item.productName} × ${item.quantity}',
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${item.totalPrice.toStringAsFixed(0)} ${AppConstants.currency}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            _row(
              'المجموع الفرعي',
              '${cart.subtotal.toStringAsFixed(0)} ${AppConstants.currency}',
            ),
            _row(
              'رسوم التوصيل',
              '${cart.deliveryFee.toStringAsFixed(0)} ${AppConstants.currency}',
            ),
            const Divider(),
            _row(
              'المجموع الكلي',
              '${cart.grandTotal.toStringAsFixed(0)} ${AppConstants.currency}',
              bold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryNote() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(AppConstants.accentColor).withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(AppConstants.accentColor).withOpacity(0.4),
        ),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'الدفع عند الاستلام - التوصيل خلال ${AppConstants.deliveryDays} أيام لجميع الولايات',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(AppConstants.secondaryColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(CartProvider cart) {
    return ElevatedButton.icon(
      onPressed: _isLoading ? null : () => _submitOrder(cart),
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.check_circle_outline),
      label: Text(_isLoading ? 'جاري الإرسال...' : 'تأكيد الطلب'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 56),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: bold
                ? Theme.of(context).textTheme.titleMedium
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style:
                (bold
                        ? Theme.of(context).textTheme.titleMedium
                        : Theme.of(context).textTheme.bodyMedium)
                    ?.copyWith(
                      color: bold
                          ? const Color(AppConstants.primaryColor)
                          : null,
                      fontWeight: bold ? FontWeight.w700 : null,
                    ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitOrder(CartProvider cart) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final order = OrderModel(
        id: const Uuid().v4(),
        customerName: _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        wilaya: _selectedWilaya!,
        address: _addressCtrl.text.trim(),
        items: List.from(cart.items),
        totalAmount: cart.grandTotal,
        status: 'pending',
        createdAt: DateTime.now(),
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
        deliveryFee: cart.deliveryFee,
      );

      await context.read<OrdersProvider>().createOrder(order);
      await cart.clearCart();

      if (!mounted) return;
      _showSuccessDialog();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: const Color(AppConstants.errorColor),
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🎉', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              'تم تأكيد طلبك!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'سنتواصل معك قريباً لتأكيد الطلب وتحديد موعد التوصيل',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/');
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
            child: const Text('العودة للرئيسية'),
          ),
        ],
      ),
    );
  }
}
