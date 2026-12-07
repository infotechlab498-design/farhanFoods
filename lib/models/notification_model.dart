class AdminNotificationModel {
  final String notificationId;
  final String orderId;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String adminUid;

  const AdminNotificationModel({
    required this.notificationId,
    required this.orderId,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.adminUid = '',
  });

  factory AdminNotificationModel.fromJson(Map<String, dynamic> json) {
    return AdminNotificationModel(
      notificationId:
          (json['NotificationID'] ?? json['notificationId'] ?? '').toString(),
      orderId: (json['OrderID'] ?? json['orderId'] ?? '').toString(),
      title: (json['Title'] ?? json['title'] ?? '').toString(),
      message: (json['Message'] ?? json['message'] ?? '').toString(),
      createdAt: DateTime.tryParse(
              (json['CreatedAt'] ?? json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isRead: _toBool(json['IsRead'] ?? json['isRead']),
      adminUid: (json['AdminUID'] ?? json['adminUid'] ?? '').toString(),
    );
  }

  AdminNotificationModel copyWith({bool? isRead}) {
    return AdminNotificationModel(
      notificationId: notificationId,
      orderId: orderId,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      adminUid: adminUid,
    );
  }

  static bool _toBool(dynamic v) {
    if (v is bool) return v;
    final s = (v ?? '').toString().toLowerCase().trim();
    return s == 'true' || s == '1' || s == 'yes';
  }
}
