import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/widgets/state_views.dart';
import '../../providers/admin_provider.dart';
import '../../providers/menu_provider.dart';

class AdminReportsScreen extends ConsumerWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adminState = ref.watch(adminDashboardProvider);
    final currency = ref.watch(settingsProvider).currency;
    final r = adminState.report;

    if (adminState.isLoading && adminState.orders.isEmpty) {
      return const LoadingView(message: 'Calculating sales reports...');
    }

    return RefreshIndicator(
      color: AppColors.deepBurgundy,
      onRefresh: () => ref.read(adminDashboardProvider.notifier).loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.successGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.successGreen.withValues(alpha: 0.35),
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: AppColors.successGreen,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Revenue figures below include Completed (Delivered) orders only. Cancelled orders are excluded and Pending revenue is listed separately.',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _ReportMetricCard(
                label: 'Daily Sales',
                value: CurrencyFormatter.format(r.todaysSales, currency: currency),
                color: AppColors.deepBurgundy,
              ),
              _ReportMetricCard(
                label: 'Weekly Sales',
                value: CurrencyFormatter.format(r.weeklySales, currency: currency),
                color: AppColors.infoBlue,
              ),
              _ReportMetricCard(
                label: 'Monthly Sales',
                value: CurrencyFormatter.format(r.monthlySales, currency: currency),
                color: AppColors.purplePreparing,
              ),
              _ReportMetricCard(
                label: 'Total Sales (Completed)',
                value: CurrencyFormatter.format(r.totalSales, currency: currency),
                color: AppColors.successGreen,
              ),
              _ReportMetricCard(
                label: 'Completed Orders',
                value: '${r.completedOrders}',
                color: AppColors.successGreen,
              ),
              _ReportMetricCard(
                label: 'Average Order Value',
                value: CurrencyFormatter.format(
                  r.averageOrderValue,
                  currency: currency,
                ),
                color: AppColors.deepBurgundy,
              ),
              _ReportMetricCard(
                label: 'Pending Revenue',
                value: CurrencyFormatter.format(
                  r.pendingRevenue,
                  currency: currency,
                ),
                color: AppColors.warningAmber,
              ),
              _ReportMetricCard(
                label: 'Cancelled Orders (Excluded)',
                value: '${r.cancelledOrders}',
                color: AppColors.errorRed,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Most Popular Products',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  if (r.popularProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'No completed product sales yet.',
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                    )
                  else ...[
                    SizedBox(
                      height: 210,
                      child: BarChart(
                        BarChartData(
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: true),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (val, _) {
                                  final i = val.toInt();
                                  if (i < 0 || i >= r.popularProducts.length) {
                                    return const SizedBox.shrink();
                                  }
                                  final name = r.popularProducts[i].productName;
                                  final shortName = name.length > 8
                                      ? '${name.substring(0, 7)}…'
                                      : name;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      shortName,
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: List.generate(
                            r.popularProducts.take(6).length,
                            (i) => BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: r.popularProducts[i].quantitySold
                                      .toDouble(),
                                  color: AppColors.deepBurgundy,
                                  width: 22,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    ...r.popularProducts.map(
                      (p) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          p.productName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('${p.quantitySold} sold'),
                        trailing: Text(
                          CurrencyFormatter.format(p.revenue, currency: currency),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepBurgundy,
                          ),
                        ),
                      ),
                    ),
                  ],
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

class _ReportMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ReportMetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 195,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.mutedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
