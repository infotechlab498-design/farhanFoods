import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/category_model.dart';
import '../../models/restaurant_settings_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  ConsumerState<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _whatsappCtrl;
  late final TextEditingController _deliveryFeeCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _currencyCtrl;
  late final TextEditingController _privacyCtrl;
  late final TextEditingController _termsCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _nameCtrl = TextEditingController(text: s.restaurantName);
    _whatsappCtrl = TextEditingController(text: s.whatsappNumber);
    _deliveryFeeCtrl =
        TextEditingController(text: s.deliveryFee.toStringAsFixed(0));
    _addressCtrl = TextEditingController(text: s.restaurantAddress);
    _hoursCtrl = TextEditingController(text: s.businessHours);
    _currencyCtrl = TextEditingController(text: s.currency);
    _privacyCtrl = TextEditingController(text: s.privacyPolicy);
    _termsCtrl = TextEditingController(text: s.termsAndConditions);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _whatsappCtrl.dispose();
    _deliveryFeeCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    _currencyCtrl.dispose();
    _privacyCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final updated = RestaurantSettingsModel(
        restaurantName: _nameCtrl.text.trim(),
        whatsappNumber: _whatsappCtrl.text.trim(),
        deliveryFee: double.tryParse(_deliveryFeeCtrl.text.trim()) ?? 0,
        restaurantAddress: _addressCtrl.text.trim(),
        businessHours: _hoursCtrl.text.trim(),
        currency: _currencyCtrl.text.trim().isEmpty
            ? 'Rs.'
            : _currencyCtrl.text.trim(),
        privacyPolicy: _privacyCtrl.text.trim(),
        termsAndConditions: _termsCtrl.text.trim(),
      );
      await ref.read(adminRepositoryProvider).updateSettings(updated);
      await ref.read(menuProvider.notifier).loadMenu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Restaurant settings saved.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addOrEditCategory([CategoryModel? existing]) async {
    final nameCtrl =
        TextEditingController(text: existing?.categoryName ?? '');
    final orderCtrl = TextEditingController(
      text: (existing?.sortOrder ?? 10).toString(),
    );
    var isActive = existing?.isActive ?? true;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Category' : 'Edit Category'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Category Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: orderCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Sort Order'),
              ),
              SwitchListTile(
                title: const Text('Active'),
                value: isActive,
                onChanged: (v) => setDialogState(() => isActive = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await ref.read(adminRepositoryProvider).saveCategory(
                      categoryId: existing?.categoryId,
                      categoryName: nameCtrl.text,
                      isActive: isActive,
                      sortOrder: int.tryParse(orderCtrl.text.trim()) ?? 0,
                    );
                await ref
                    .read(adminDashboardProvider.notifier)
                    .refreshProducts();
                ref.read(menuProvider.notifier).loadMenu();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminDashboardProvider).categories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Restaurant Configuration',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  validator: (v) => AppValidators.requiredField(
                    v,
                    fieldName: 'Restaurant Name',
                  ),
                  decoration:
                      const InputDecoration(labelText: 'Restaurant Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _whatsappCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Restaurant WhatsApp Number',
                    hintText: '03XXXXXXXXX or 923XXXXXXXXX',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _deliveryFeeCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            AppValidators.price(v, label: 'Delivery Fee'),
                        decoration:
                            const InputDecoration(labelText: 'Delivery Fee'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _currencyCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Currency (e.g. Rs.)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Restaurant Address'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Business Hours'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _privacyCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Privacy Policy'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _termsCtrl,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Terms and Conditions'),
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Save Settings',
                  isLoading: _saving,
                  onPressed: _saveSettings,
                ),
                const SizedBox(height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Product Categories',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _addOrEditCategory(),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Category'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: categories.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text('No categories loaded.'),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: categories.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final cat = categories[idx];
                            return ListTile(
                              title: Text(cat.categoryName),
                              subtitle: Text(
                                'Order: ${cat.sortOrder} · ${cat.isActive ? "Active" : "Inactive"}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _addOrEditCategory(cat),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
