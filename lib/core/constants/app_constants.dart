class AppConstants {
  AppConstants._();

  static const String appName = 'Farhan Foods';
  static const String tagline = 'Good Food · Good Mood';
  static const String defaultCurrency = 'Rs.';

  static const String portionHalf = 'Half';
  static const String portionFull = 'Full';

  static const String statusPending = 'Pending';
  static const String statusAccepted = 'Accepted';
  static const String statusPreparing = 'Preparing';
  static const String statusReady = 'Ready';
  static const String statusOutForDelivery = 'Out for Delivery';
  static const String statusDelivered = 'Delivered';
  static const String statusCancelled = 'Cancelled';

  static const List<String> orderStatuses = [
    statusPending,
    statusAccepted,
    statusPreparing,
    statusReady,
    statusOutForDelivery,
    statusDelivered,
    statusCancelled,
  ];

  static const List<String> customerFilterStatuses = [
    'All',
    statusPending,
    statusAccepted,
    statusPreparing,
    statusDelivered,
    statusCancelled,
  ];

  static const List<String> adminOrderFilterTabs = [
    'New Orders',
    statusPending,
    statusAccepted,
    statusPreparing,
    statusReady,
    statusOutForDelivery,
    statusDelivered,
    statusCancelled,
  ];

  static const String whatsappNotSent = 'Not Sent';
  static const String whatsappOpenedByCustomer = 'Opened by Customer';
  static const String whatsappConfirmedByAdmin = 'Confirmed';

  static const Duration apiTimeout = Duration(seconds: 25);
  static const int defaultPageSize = 20;
}
