import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';

class AdminShell extends ConsumerStatefulWidget {
  final String currentLocation;
  final Widget child;

  const AdminShell({
    super.key,
    required this.currentLocation,
    required this.child,
  });

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(adminDashboardProvider.notifier).loadAll());
  }

  String _pageTitle() {
    final loc = widget.currentLocation;
    if (loc.startsWith(AppRoutes.adminOrders)) return 'Orders Management';
    if (loc.startsWith(AppRoutes.adminProducts)) return 'Manage Products';
    if (loc.startsWith(AppRoutes.adminCustomers)) return 'Customers';
    if (loc.startsWith(AppRoutes.adminReports)) return 'Sales Reports';
    if (loc.startsWith(AppRoutes.adminSettings)) return 'Restaurant Settings';
    return 'Dashboard';
  }

  void _openNotificationsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          final state = ref.watch(adminDashboardProvider);
          return SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.65,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Notifications (${state.unreadNotificationCount} unread)',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (state.unreadNotificationCount > 0)
                        TextButton(
                          onPressed: () => ref
                              .read(adminDashboardProvider.notifier)
                              .markAllNotificationsRead(),
                          child: const Text('Mark All Read'),
                        ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: state.notifications.isEmpty
                      ? const Center(
                          child: Text(
                            'No notifications yet.',
                            style: TextStyle(color: AppColors.mutedText),
                          ),
                        )
                      : ListView.separated(
                          itemCount: state.notifications.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (_, idx) {
                            final n = state.notifications[idx];
                            return ListTile(
                              tileColor: n.isRead
                                  ? null
                                  : AppColors.goldenAccent.withValues(alpha: 0.1),
                              leading: CircleAvatar(
                                backgroundColor: n.isRead
                                    ? AppColors.softSand
                                    : AppColors.deepBurgundy,
                                child: Icon(
                                  Icons.notifications_active_outlined,
                                  size: 18,
                                  color: n.isRead
                                      ? AppColors.mutedText
                                      : AppColors.white,
                                ),
                              ),
                              title: Text(
                                n.title,
                                style: TextStyle(
                                  fontWeight: n.isRead
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    n.message,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    CurrencyFormatter.formatShortTime(
                                      n.createdAt,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () async {
                                if (!n.isRead) {
                                  await ref
                                      .read(adminDashboardProvider.notifier)
                                      .markNotificationRead(n.notificationId);
                                }
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (n.orderId.isNotEmpty && mounted) {
                                  context.push(
                                    '${AppRoutes.adminOrderDetails}/${n.orderId}',
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width >= 860;
    final adminState = ref.watch(adminDashboardProvider);
    final userName = ref.watch(authProvider).user?.name ?? 'Admin';

    final sidebar = _AdminSidebar(
      currentLocation: widget.currentLocation,
      newOrdersCount: adminState.newOrdersCount,
      onNavigate: (route) {
        if (!isWide) Navigator.of(context).maybePop();
        context.go(route);
      },
      onLogout: () => ref.read(authProvider.notifier).signOut(),
    );

    return Scaffold(
      backgroundColor: AppColors.warmCream,
      drawer: isWide ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (isWide) SizedBox(width: 240, child: sidebar),
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.of(context).padding.top + 8,
                    16,
                    10,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    border: Border(
                      bottom: BorderSide(color: AppColors.borderLight),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (!isWide)
                        Builder(
                          builder: (ctx) => IconButton(
                            icon: const Icon(Icons.menu_rounded),
                            onPressed: () => Scaffold.of(ctx).openDrawer(),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          _pageTitle(),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh Data',
                        onPressed: () => ref
                            .read(adminDashboardProvider.notifier)
                            .loadAll(),
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed: _openNotificationsSheet,
                            icon: const Icon(Icons.notifications_outlined),
                          ),
                          if (adminState.unreadNotificationCount > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.errorRed,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${adminState.unreadNotificationCount}',
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.softSand,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 16,
                              color: AppColors.deepBurgundy,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              userName.split(' ').first,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends StatelessWidget {
  final String currentLocation;
  final int newOrdersCount;
  final void Function(String route) onNavigate;
  final VoidCallback onLogout;

  const _AdminSidebar({
    required this.currentLocation,
    required this.newOrdersCount,
    required this.onNavigate,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.deepBurgundy,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: Column(
                children: [
                  const Icon(
                    Icons.restaurant_menu_rounded,
                    color: AppColors.goldenAccent,
                    size: 32,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Farhan Foods',
                    style: GoogleFonts.playfairDisplay(
                      color: AppColors.goldenAccent,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Text(
                    'Admin Console',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 8),
            _NavItem(
              icon: Icons.dashboard_outlined,
              label: 'Dashboard',
              selected: currentLocation == AppRoutes.adminDashboard,
              onTap: () => onNavigate(AppRoutes.adminDashboard),
            ),
            _NavItem(
              icon: Icons.receipt_long_outlined,
              label: 'Orders',
              badgeCount: newOrdersCount,
              selected: currentLocation.startsWith(AppRoutes.adminOrders),
              onTap: () => onNavigate(AppRoutes.adminOrders),
            ),
            _NavItem(
              icon: Icons.fastfood_outlined,
              label: 'Products',
              selected: currentLocation.startsWith(AppRoutes.adminProducts),
              onTap: () => onNavigate(AppRoutes.adminProducts),
            ),
            _NavItem(
              icon: Icons.people_outline_rounded,
              label: 'Customers',
              selected: currentLocation.startsWith(AppRoutes.adminCustomers),
              onTap: () => onNavigate(AppRoutes.adminCustomers),
            ),
            _NavItem(
              icon: Icons.bar_chart_rounded,
              label: 'Reports',
              selected: currentLocation.startsWith(AppRoutes.adminReports),
              onTap: () => onNavigate(AppRoutes.adminReports),
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              label: 'Settings',
              selected: currentLocation.startsWith(AppRoutes.adminSettings),
              onTap: () => onNavigate(AppRoutes.adminSettings),
            ),
            const Spacer(),
            const Divider(color: Colors.white24, height: 1),
            _NavItem(
              icon: Icons.logout_rounded,
              label: 'Logout',
              selected: false,
              onTap: onLogout,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: selected
            ? AppColors.white.withValues(alpha: 0.16)
            : Colors.transparent,
        leading: Icon(
          icon,
          color: selected ? AppColors.goldenAccent : Colors.white70,
          size: 21,
        ),
        title: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.white : Colors.white.withValues(alpha: 0.85),
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
        trailing: badgeCount > 0
            ? Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.errorRed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$badgeCount',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
