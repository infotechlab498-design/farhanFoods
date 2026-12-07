import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/routing/app_router.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/sales_report_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminDashboardProvider);
    final currency = ref.watch(settingsProvider).currency;

    if (adminState.isLoading && adminState.orders.isEmpty) {
      return const LoadingView(message: 'Loading admin dashboard...');
    }

    if (adminState.errorMessage != null && adminState.orders.isEmpty) {
      return ErrorStateView(
        message: adminState.errorMessage!,
        onRetry: () => ref.read(adminDashboardProvider.notifier).loadAll(),
      );
    }

    final r = adminState.report;
    final recentOrders = adminState.orders.take(5).toList();

    final kpis = [
      _KpiItem(
        'Total Orders',
        '${r.totalOrders}',
        Icons.receipt_long_rounded,
        AppColors.infoBlue,
      ),
      _KpiItem(
        "Today's Orders",
        '${r.todaysOrders}',
        Icons.today_rounded,
        AppColors.successGreen,
      ),
      _KpiItem(
        'Pending Orders',
        '${r.pendingOrders}',
        Icons.pending_actions_rounded,
        AppColors.warningAmber,
      ),
      _KpiItem(
        'Accepted Orders',
        '${r.acceptedOrders}',
        Icons.thumb_up_alt_outlined,
        AppColors.infoBlue,
      ),
      _KpiItem(
        'Completed Orders',
        '${r.completedOrders}',
        Icons.check_circle_outline_rounded,
        AppColors.successGreen,
      ),
      _KpiItem(
        'Cancelled Orders',
        '${r.cancelledOrders}',
        Icons.cancel_outlined,
        AppColors.errorRed,
      ),
      _KpiItem(
        "Today's Sales",
        CurrencyFormatter.format(r.todaysSales, currency: currency),
        Icons.payments_outlined,
        AppColors.deepBurgundy,
      ),
      _KpiItem(
        'Total Sales',
        CurrencyFormatter.format(r.totalSales, currency: currency),
        Icons.account_balance_wallet_outlined,
        AppColors.deepBurgundy,
      ),
      _KpiItem(
        'Total Customers',
        '${r.totalCustomers}',
        Icons.people_outline_rounded,
        AppColors.purplePreparing,
      ),
    ];

    return RefreshIndicator(
      color: AppColors.deepBurgundy,
      onRefresh: () => ref.read(adminDashboardProvider.notifier).loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // KPI Grid
          LayoutBuilder(
            builder: (context, constraints) {
              final crossAxisCount = constraints.maxWidth >= 900
                  ? 3
                  : (constraints.maxWidth >= 560 ? 3 : 2);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: kpis.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: constraints.maxWidth >= 560 ? 2.1 : 1.55,
                ),
                itemBuilder: (_, idx) {
                  final kpi = kpis[idx];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: kpi.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(kpi.icon, color: kpi.color, size: 18),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  kpi.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.mutedText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            kpi.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: kpi.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 18),

          // Chart + Recent Orders responsive row/column
          LayoutBuilder(
            builder: (context, constraints) {
              final chartCard = _SalesChartCard(
                points: r.salesOverview,
                currency: currency,
              );
              final recentOrdersCard = Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Recent Orders',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.adminOrders),
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (recentOrders.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              'No orders received yet.',
                              style: TextStyle(color: AppColors.mutedText),
                            ),
                          ),
                        )
                      else
                        ...recentOrders.map(
                          (o) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              '#${o.orderId} · ${o.customerName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Text(
                              CurrencyFormatter.formatShortTime(o.createdAt),
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.format(
                                    o.total,
                                    currency: currency,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.deepBurgundy,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                StatusBadge(
                                  status: o.status,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => context.push(
                              '${AppRoutes.adminOrderDetails}/${o.orderId}',
                              extra: o,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );

              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: chartCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: recentOrdersCard),
                  ],
                );
              }
              return Column(
                children: [
                  chartCard,
                  const SizedBox(height: 16),
                  recentOrdersCard,
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          // Popular Products Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Popular Products',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (r.popularProducts.isEmpty)
                    const Text(
                      'Popular dish statistics will appear once orders are completed.',
                      style: TextStyle(color: AppColors.mutedText),
                    )
                  else
                    ...r.popularProducts.take(5).map(
                          (item) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(
                              backgroundColor:
                                  AppColors.deepBurgundy.withValues(alpha: 0.1),
                              child: const Icon(
                                Icons.local_dining_rounded,
                                color: AppColors.deepBurgundy,
                                size: 18,
                              ),
                            ),
                            title: Text(
                              item.productName,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text('${item.quantitySold} portions sold'),
                            trailing: Text(
                              CurrencyFormatter.format(
                                item.revenue,
                                currency: currency,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepBurgundy,
                              ),
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _KpiItem {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiItem(this.label, this.value, this.icon, this.color);
}

class _SalesChartCard extends StatelessWidget {
  final List<DailySalesPoint> points;
  final String currency;

  const _SalesChartCard({
    required this.points,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final hasData = points.isNotEmpty && points.any((p) => p.amount > 0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sales Overview (Completed Orders)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: !hasData
                  ? const Center(
                      child: Text(
                        'No completed sales data in this period yet.',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.borderLight,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 1,
                              getTitlesWidget: (val, _) {
                                final idx = val.toInt();
                                if (idx < 0 || idx >= points.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    points[idx].label,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.mutedText,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            color: AppColors.deepBurgundy,
                            barWidth: 3,
                            dotData: const FlDotData(show: true),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.deepBurgundy
                                  .withValues(alpha: 0.12),
                            ),
                            spots: List.generate(
                              points.length,
                              (i) => FlSpot(
                                i.toDouble(),
                                points[i].amount,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
