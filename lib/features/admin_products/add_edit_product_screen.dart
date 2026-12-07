import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/product_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final ProductModel? existingProduct;

  const AddEditProductScreen({super.key, this.existingProduct});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _imageUrlCtrl;
  late final TextEditingController _halfPriceCtrl;
  late final TextEditingController _fullPriceCtrl;

  late String _category;
  late bool _isAvailable;
  late bool _isFeatured;
  late bool _isActive;
  bool _uploadingImage = false;
  bool _saving = false;

  bool get isEditing => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingProduct;
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    _descCtrl = TextEditingController(text: p?.description ?? '');
    _imageUrlCtrl = TextEditingController(text: p?.imageUrl ?? '');
    _halfPriceCtrl = TextEditingController(
      text: p != null && p.halfPrice > 0 ? p.halfPrice.toStringAsFixed(0) : '',
    );
    _fullPriceCtrl = TextEditingController(
      text: p != null && p.fullPrice > 0 ? p.fullPrice.toStringAsFixed(0) : '',
    );
    _category = p?.category ?? 'Desi Food';
    _isAvailable = p?.isAvailable ?? true;
    _isFeatured = p?.isFeatured ?? false;
    _isActive = p?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _imageUrlCtrl.dispose();
    _halfPriceCtrl.dispose();
    _fullPriceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 960,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() => _uploadingImage = true);
    try {
      final bytes = await picked.readAsBytes();
      final base64Str = base64Encode(bytes);
      final ext = picked.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg';

      final uploadedUrl = await ref
          .read(adminRepositoryProvider)
          .uploadProductImage(
            fileName: picked.name,
            base64Data: base64Str,
            mimeType: ext,
          );

      if (!mounted) return;
      setState(() {
        _imageUrlCtrl.text = uploadedUrl;
        _uploadingImage = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product image uploaded successfully.')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploadingImage = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    final half = double.tryParse(_halfPriceCtrl.text.trim()) ?? 0;
    final full = double.tryParse(_fullPriceCtrl.text.trim()) ?? 0;

    if (half <= 0 && full <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one of Half Price or Full Price must be greater than 0.'),
          backgroundColor: AppColors.errorRed,
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(adminRepositoryProvider).saveProduct(
            productId: widget.existingProduct?.productId,
            name: _nameCtrl.text,
            description: _descCtrl.text,
            category: _category,
            imageUrl: _imageUrlCtrl.text,
            halfPrice: half,
            fullPrice: full,
            isAvailable: _isAvailable,
            isFeatured: _isFeatured,
            isActive: _isActive,
          );
      await ref.read(adminDashboardProvider.notifier).refreshProducts();
      ref.read(menuProvider.notifier).loadMenu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing ? 'Product updated.' : 'Product added to menu.',
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref
        .watch(adminDashboardProvider)
        .categories
        .map((c) => c.categoryName)
        .toList();
    if (!categories.contains(_category)) {
      categories.insert(0, _category);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => context.pop(),
                    ),
                    Text(
                      isEditing ? 'Edit Product' : 'Add Product',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Image upload box
                InkWell(
                  onTap: _uploadingImage ? null : _pickAndUploadImage,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    height: 170,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.borderLight,
                        width: 1.4,
                      ),
                    ),
                    child: _uploadingImage
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.deepBurgundy,
                            ),
                          )
                        : _imageUrlCtrl.text.trim().isNotEmpty
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  FoodImageView(
                                    imageUrl: _imageUrlCtrl.text.trim(),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  Positioned(
                                    right: 10,
                                    bottom: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black54,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'Change Image',
                                        style: TextStyle(
                                          color: AppColors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 40,
                                    color: AppColors.deepBurgundy,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Upload Image (Tap to select)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Or paste an image URL below',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _imageUrlCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Image URL (optional)',
                    prefixIcon: Icon(Icons.link_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  validator: (v) =>
                      AppValidators.requiredField(v, fieldName: 'Product Name'),
                  decoration: const InputDecoration(labelText: 'Product Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _halfPriceCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.price(
                          v,
                          label: 'Half Price',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Half Price (Rs.)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _fullPriceCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) => AppValidators.price(
                          v,
                          label: 'Full Price',
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Full Price (Rs.)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('Available for Ordering'),
                        value: _isAvailable,
                        activeThumbColor: AppColors.successGreen,
                        onChanged: (v) => setState(() => _isAvailable = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Featured / Popular Dish'),
                        value: _isFeatured,
                        activeThumbColor: AppColors.deepBurgundy,
                        onChanged: (v) => setState(() => _isFeatured = v),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        title: const Text('Active (Visible in Menu)'),
                        value: _isActive,
                        activeThumbColor: AppColors.deepBurgundy,
                        onChanged: (v) => setState(() => _isActive = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: isEditing ? 'Update Product' : 'Save Product',
                  isLoading: _saving,
                  onPressed: _saveProduct,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
