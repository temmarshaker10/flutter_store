// lib/presentation/screens/admin/settings/admin_settings_screen.dart

import 'package:flutter/material.dart';
import '../../../../data/models/settings_model.dart';
import '../../../../data/repositories/firebase_service.dart';
import '../../../../core/constants/app_constants.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _service = FirebaseService();
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _sloganCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _instagramCtrl = TextEditingController();
  final _deliveryDaysCtrl = TextEditingController();
  final _deliveryFeeCtrl = TextEditingController();
  bool _isStoreOpen = true;
  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final settings = await _service.getSettings();
    setState(() {
      _nameCtrl.text = settings.storeName;
      _sloganCtrl.text = settings.storeSlogan;
      _whatsappCtrl.text = settings.whatsappNumber;
      _instagramCtrl.text = settings.instagramUrl;
      _deliveryDaysCtrl.text = settings.deliveryDays.toString();
      _deliveryFeeCtrl.text = settings.deliveryFee.toString();
      _isStoreOpen = settings.isStoreOpen;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppConstants.backgroundColor),
      appBar: AppBar(
        title: const Text('إعدادات المتجر'),
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(AppConstants.textDark),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      children: [
                        _buildStoreInfoCard(),
                        const SizedBox(height: 16),
                        _buildContactCard(),
                        const SizedBox(height: 16),
                        _buildDeliveryCard(),
                        const SizedBox(height: 16),
                        _buildStoreStatusCard(),
                        const SizedBox(height: 24),
                        _buildSaveButton(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildStoreInfoCard() => _buildCard(
    'معلومات المتجر',
    Icons.store_outlined,
    Column(
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(
            labelText: 'اسم المتجر',
            prefixIcon: Icon(Icons.store),
          ),
          validator: (v) => (v?.isEmpty ?? true) ? 'مطلوب' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _sloganCtrl,
          decoration: const InputDecoration(
            labelText: 'الشعار / العبارة',
            prefixIcon: Icon(Icons.format_quote),
          ),
        ),
      ],
    ),
  );

  Widget _buildContactCard() => _buildCard(
    'معلومات التواصل',
    Icons.contact_phone_outlined,
    Column(
      children: [
        TextFormField(
          controller: _whatsappCtrl,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'رقم الواتساب',
            prefixIcon: Icon(Icons.phone),
            hintText: '213XXXXXXXXX',
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _instagramCtrl,
          decoration: const InputDecoration(
            labelText: 'رابط الإنستغرام',
            prefixIcon: Icon(Icons.link),
          ),
        ),
      ],
    ),
  );

  Widget _buildDeliveryCard() => _buildCard(
    'إعدادات التوصيل',
    Icons.local_shipping_outlined,
    Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _deliveryDaysCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'مدة التوصيل (أيام)',
              prefixIcon: Icon(Icons.timer_outlined),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _deliveryFeeCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'رسوم التوصيل',
              prefixIcon: const Icon(Icons.attach_money),
              suffix: Text(AppConstants.currency),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildStoreStatusCard() => _buildCard(
    'حالة المتجر',
    Icons.power_settings_new,
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(_isStoreOpen ? 'المتجر مفتوح 🟢' : 'المتجر مغلق 🔴'),
      subtitle: Text(
        _isStoreOpen
            ? 'الزبائن يمكنهم تقديم طلبات'
            : 'لا يمكن تقديم طلبات حالياً',
      ),
      value: _isStoreOpen,
      onChanged: (v) => setState(() => _isStoreOpen = v),
      activeColor: const Color(AppConstants.primaryColor),
    ),
  );

  Widget _buildCard(String title, IconData icon, Widget child) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(AppConstants.primaryColor)),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton.icon(
      onPressed: _isSaving ? null : _saveSettings,
      icon: _isSaving
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.save),
      label: Text(_isSaving ? 'جاري الحفظ...' : 'حفظ الإعدادات'),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
      ),
    );
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final settings = StoreSettings(
        storeName: _nameCtrl.text.trim(),
        storeSlogan: _sloganCtrl.text.trim(),
        whatsappNumber: _whatsappCtrl.text.trim(),
        instagramUrl: _instagramCtrl.text.trim(),
        deliveryDays: int.tryParse(_deliveryDaysCtrl.text) ?? 3,
        deliveryFee: double.tryParse(_deliveryFeeCtrl.text) ?? 500,
        isStoreOpen: _isStoreOpen,
      );
      await _service.saveSettings(settings);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ الإعدادات بنجاح ✓'),
          backgroundColor: Color(AppConstants.successColor),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ: $e'),
          backgroundColor: const Color(AppConstants.errorColor),
        ),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }
}
