import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/app_exceptions.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/state_views.dart';
import '../../models/product_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() =>
      _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  final _searchCtrl = TextEditingController();
  String _selectedCategory = 'All';
  bool _seeding = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _toggleAvailability(ProductModel p, bool newVal) async {
    try {
      await ref.read(adminRepositoryProvider).toggleProductAvailability(
            productId: p.productId,
            isAvailable: newVal,
          );
      await ref.read(adminDashboardProvider.notifier).refreshProducts();
      ref.read(menuProvider.notifier).loadMenu();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _toggleActive(ProductModel p, bool newVal) async {
    try {
      await ref.read(adminRepositoryProvider).toggleProductAvailability(
            productId: p.productId,
            isActive: newVal,
          );
      await ref.read(adminDashboardProvider.notifier).refreshProducts();
      ref.read(menuProvider.notifier).loadMenu();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _softDelete(ProductModel p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Archive Product?'),
        content: Text(
          'Soft-delete "${p.name}"? It will be hidden from the customer menu while preserving historical order records.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'Archive',
              style: TextStyle(color: AppColors.errorRed),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await ref.read(adminRepositoryProvider).softDeleteProduct(p.productId);
      await ref.read(adminDashboardProvider.notifier).refreshProducts();
      ref.read(menuProvider.notifier).loadMenu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${p.name} archived.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ErrorMapper.toUserMessage(e)),
          backgroundColor: AppColors.errorRed,
        ),
      );
    }
  }

  Future<void> _seedMenu() async {
    setState(() => _seeding = true);
    try {
      await ref.read(adminRepositoryProvider).seedInitialProducts();
      await ref.read(adminDashboardProvider.notifier).refreshProducts();
      ref.read(menuProvider.notifier).loadMenu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Initial Farhan Foods menu seeded into Google Sheets.'),
        ),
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
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final adminState = ref.watch(adminDashboardProvider);
    final currency = ref.watch(settingsProvider).currency;
    final query = _searchCtrl.text.trim().toLowerCase();

    final categoryNames = [
      'All',
      ...adminState.categories.map((c) => c.categoryName),
    ];

    final filtered = adminState.products.where((p) {
      final matchCat = _selectedCategory == 'All' ||
          p.category.toLowerCase() == _selectedCategory.toLowerCase();
      final matchSearch = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.category.toLowerCase().contains(query);
      return matchCat && matchSearch;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: Icon(Icons.search_rounded),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.successGreen,
                  minimumSize: const Size(138, 50),
                ),
                onPressed: () => context.push(AppRoutes.adminAddProduct),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add Product'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categoryNames.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, idx) {
              final cat = categoryNames[idx];
              final selected = _selectedCategory == cat;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                selectedColor: AppColors.deepBurgundy,
                labelStyle: TextStyle(
                  color: selected ? AppColors.white : AppColors.darkText,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _selectedCategory = cat),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: adminState.isLoading && adminState.products.isEmpty
              ? const LoadingView(message: 'Loading products...')
              : filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.fastfood_outlined,
                      title: 'No Products Found',
                      subtitle:
                          'Add products manually or seed the initial Farhan Foods menu.',
                      actionLabel: _seeding ? 'Seeding...' : 'Seed Menu Items',
                      onAction: _seeding ? null : _seedMenu,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final p = filtered[idx];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                FoodImageView(
                                  imageUrl: p.imageUrl,
                                  width: 66,
                                  height: 66,
                                  borderRadius: BorderRadius.circular(12),
                                  fallbackLabel: p.name,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p.name,
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15,
                                                decoration: p.isActive
                                                    ? null
                                                    : TextDecoration
                                                        .lineThrough,
                                              ),
                                            ),
                                          ),
                                          if (!p.isActive)
                                            const Text(
                                              'Disabled',
                                              style: TextStyle(
                                                color: AppColors.errorRed,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                      Text(
                                        '${p.category} · ${CurrencyFormatter.formatRange(p.halfPrice, p.fullPrice, currency: currency)}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.deepBurgundy,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 12,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text(
                                                'Available',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                              Switch(
                                                value: p.isAvailable,
                                                activeThumbColor:
                                                    AppColors.successGreen,
                                                onChanged: (v) =>
                                                    _toggleAvailability(p, v),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Text(
                                                'Active',
                                                style: TextStyle(fontSize: 12),
                                              ),
                                              Switch(
                                                value: p.isActive,
                                                activeThumbColor:
                                                    AppColors.deepBurgundy,
                                                onChanged: (v) =>
                                                    _toggleActive(p, v),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit Product',
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: AppColors.infoBlue,
                                      ),
                                      onPressed: () => context.push(
                                        '${AppRoutes.adminEditProduct}/${p.productId}',
                                        extra: p,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Archive Product',
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.errorRed,
                                      ),
                                      onPressed: () => _softDelete(p),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
