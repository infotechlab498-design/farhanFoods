class DailySalesPoint {
  final String label;
  final double amount;
  final int orderCount;

  const DailySalesPoint({
    required this.label,
    required this.amount,
    required this.orderCount,
  });

  factory DailySalesPoint.fromJson(Map<String, dynamic> json) {
    return DailySalesPoint(
      label: (json['label'] ?? '').toString(),
      amount: _toDouble(json['amount']),
      orderCount: _toInt(json['orderCount']),
    );
  }

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse((v ?? '0').toString()) ?? 0;
  static int _toInt(dynamic v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse((v ?? '0').toString()) ?? 0);
}

class PopularProductStat {
  final String productId;
  final String productName;
  final int quantitySold;
  final double revenue;

  const PopularProductStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });

  factory PopularProductStat.fromJson(Map<String, dynamic> json) {
    return PopularProductStat(
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      quantitySold: _toInt(json['quantitySold']),
      revenue: _toDouble(json['revenue']),
    );
  }

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse((v ?? '0').toString()) ?? 0;
  static int _toInt(dynamic v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse((v ?? '0').toString()) ?? 0);
}

class SalesReportModel {
  final int totalOrders;
  final int todaysOrders;
  final int pendingOrders;
  final int acceptedOrders;
  final int completedOrders;
  final int cancelledOrders;
  final int totalCustomers;
  final double todaysSales;
  final double weeklySales;
  final double monthlySales;
  final double totalSales;
  final double pendingRevenue;
  final double averageOrderValue;
  final List<DailySalesPoint> salesOverview;
  final List<PopularProductStat> popularProducts;

  const SalesReportModel({
    this.totalOrders = 0,
    this.todaysOrders = 0,
    this.pendingOrders = 0,
    this.acceptedOrders = 0,
    this.completedOrders = 0,
    this.cancelledOrders = 0,
    this.totalCustomers = 0,
    this.todaysSales = 0,
    this.weeklySales = 0,
    this.monthlySales = 0,
    this.totalSales = 0,
    this.pendingRevenue = 0,
    this.averageOrderValue = 0,
    this.salesOverview = const [],
    this.popularProducts = const [],
  });

  factory SalesReportModel.fromJson(Map<String, dynamic> json) {
    final overviewList = (json['salesOverview'] as List<dynamic>? ?? [])
        .map((e) => DailySalesPoint.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final popularList = (json['popularProducts'] as List<dynamic>? ?? [])
        .map((e) => PopularProductStat.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    return SalesReportModel(
      totalOrders: _toInt(json['totalOrders']),
      todaysOrders: _toInt(json['todaysOrders']),
      pendingOrders: _toInt(json['pendingOrders']),
      acceptedOrders: _toInt(json['acceptedOrders']),
      completedOrders: _toInt(json['completedOrders']),
      cancelledOrders: _toInt(json['cancelledOrders']),
      totalCustomers: _toInt(json['totalCustomers']),
      todaysSales: _toDouble(json['todaysSales']),
      weeklySales: _toDouble(json['weeklySales']),
      monthlySales: _toDouble(json['monthlySales']),
      totalSales: _toDouble(json['totalSales']),
      pendingRevenue: _toDouble(json['pendingRevenue']),
      averageOrderValue: _toDouble(json['averageOrderValue']),
      salesOverview: overviewList,
      popularProducts: popularList,
    );
  }

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse((v ?? '0').toString()) ?? 0;
  static int _toInt(dynamic v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse((v ?? '0').toString()) ?? 0);
}
