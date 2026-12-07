import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/widgets/food_image_view.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/menu_provider.dart';
import '../../providers/service_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _openWhatsAppContact() async {
    final settings = ref.read(settingsProvider);
    if (settings.whatsappNumber.trim().isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Restaurant WhatsApp number is not configured yet.'),
        ),
      );
      return;
    }

    final launched = await ref.read(whatsappServiceProvider).openSupportChat(
          restaurantPhone: settings.whatsappNumber,
          restaurantName: settings.restaurantName,
        );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WhatsApp is not available on this device.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final menu = ref.watch(menuProvider);
    final cartCount = ref.watch(cartProvider).totalItemCount;
    final userName = auth.user?.name.split(' ').first ?? 'Guest';
    final currency = menu.settings.currency;

    final categoryNames = [
      'All',
      ...menu.categories
          .where((c) => c.isActive)
          .map((c) => c.categoryName),
    ];

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      body: RefreshIndicator(
        color: AppColors.deepBurgundy,
        onRefresh: () => ref.read(menuProvider.notifier).loadMenu(),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  18,
                  MediaQuery.of(context).padding.top + 12,
                  18,
                  20,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.deepBurgundy,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(26),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.white.withOpacity(0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.restaurant_menu_rounded,
                            color: AppColors.goldenAccent,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                menu.settings.restaurantName,
                                style: GoogleFonts.playfairDisplay(
                                  color: AppColors.goldenAccent,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Assalam-o-Alaikum, $userName',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Contact Restaurant on WhatsApp',
                          onPressed: _openWhatsAppContact,
                          icon: const Icon(
                            Icons.chat_rounded,
                            color: AppColors.whatsAppGreen,
                          ),
                        ),
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            IconButton(
                              tooltip: 'View Cart',
                              onPressed: () => context.push(AppRoutes.cart),
                              icon: const Icon(
                                Icons.shopping_cart_outlined,
                                color: AppColors.white,
                              ),
                            ),
                            if (cartCount > 0)
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.goldenAccent,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$cartCount',
                                    style: const TextStyle(
                                      color: AppColors.darkText,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Hero Promo Banner matching Farhan Foods showcase
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF47100F),
                            AppColors.restaurantRed,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Delicious Food\nDelivered to You',
                                  style: TextStyle(
                                    color: AppColors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                InkWell(
                                  onTap: () => context.push(AppRoutes.menu),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.goldenAccent,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Order Now',
                                          style: TextStyle(
                                            color: AppColors.darkText,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        SizedBox(width: 4),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 15,
                                          color: AppColors.darkText,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 84,
                            height: 84,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.goldenAccent.withOpacity(0.16,
                              ),
                              border: Border.all(
                                color: AppColors.goldenAccent.withOpacity(0.45,
                                ),
                              ),
                            ),
                            child: const Icon(
                              Icons.dinner_dining_rounded,
                              size: 44,
                              color: AppColors.goldenAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (v) =>
                      ref.read(menuProvider.notifier).setSearchQuery(v),
                  decoration: InputDecoration(
                    hintText: 'Search menu...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              ref
                                  .read(menuProvider.notifier)
                                  .setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
            ),

            // Food Categories
            SliverToBoxAdapter(
              child: SizedBox(
                height: 54,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryNames.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final cat = categoryNames[index];
                    final selected = menu.selectedCategory == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      onSelected: (_) =>
                          ref.read(menuProvider.notifier).setCategory(cat),
                      selectedColor: AppColors.deepBurgundy,
                      labelStyle: TextStyle(
                        color: selected ? AppColors.white : AppColors.darkText,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ),

            if (menu.isLoading && menu.products.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: LoadingView(message: 'Loading Farhan Foods menu...'),
              )
            else if (menu.errorMessage != null && menu.products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorStateView(
                  message: menu.errorMessage!,
                  onRetry: () => ref.read(menuProvider.notifier).loadMenu(),
                ),
              )
            else if (menu.activeProducts.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyStateView(
                  icon: Icons.restaurant_rounded,
                  title: 'Menu Coming Soon',
                  subtitle:
                      'No dishes are currently published. Pull to refresh or check back shortly.',
                ),
              )
            else ...[
              // Featured / Popular Dishes section (when no active search filter)
              if (menu.searchQuery.isEmpty &&
                  menu.selectedCategory == 'All' &&
                  menu.popularProducts.isNotEmpty) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Popular Dishes',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.push(AppRoutes.menu),
                          child: const Text(
                            'See All →',
                            style: TextStyle(
                              color: AppColors.deepBurgundy,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.88,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final product = menu.popularProducts[index];
                        return ProductGridCard(
                          product: product,
                          currency: currency,
                          onTap: () => context.push(
                            '${AppRoutes.productDetails}/${product.productId}',
                            extra: product,
                          ),
                        );
                      },
                      childCount: menu.popularProducts.length,
                    ),
                  ),
                ),
              ],

              // Complete Menu Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        menu.selectedCategory == 'All'
                            ? 'Complete Menu'
                            : menu.selectedCategory,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${menu.filteredProducts.length} items',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (menu.filteredProducts.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: EmptyStateView(
                      icon: Icons.search_off_rounded,
                      title: 'No Matching Dishes',
                      subtitle: 'Try another keyword or switch food category.',
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                  sliver: SliverList.separated(
                    itemCount: menu.filteredProducts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final product = menu.filteredProducts[index];
                      return ProductListCard(
                        product: product,
                        currency: currency,
                        onTap: () => context.push(
                          '${AppRoutes.productDetails}/${product.productId}',
                          extra: product,
                        ),
                      );
                    },
                  ),
                ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.deepBurgundy.withOpacity(0.12),
        selectedIndex: 0,
        onDestinationSelected: (idx) {
          switch (idx) {
            case 0:
              break;
            case 1:
              context.push(AppRoutes.myOrders);
              break;
            case 2:
              context.push(AppRoutes.cart);
              break;
            case 3:
              context.push(AppRoutes.profile);
              break;
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.deepBurgundy),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon:
                Icon(Icons.receipt_long_rounded, color: AppColors.deepBurgundy),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(
                Icons.shopping_cart_rounded,
                color: AppColors.deepBurgundy,
              ),
            ),
            label: 'Cart',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon:
                Icon(Icons.person_rounded, color: AppColors.deepBurgundy),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
