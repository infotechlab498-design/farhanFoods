class DeliveryAddressModel {
  final String id;
  final String label;
  final String houseNo;
  final String street;
  final String area;
  final String city;
  final String fullAddress;
  final double? latitude;
  final double? longitude;

  const DeliveryAddressModel({
    required this.id,
    this.label = 'Home',
    this.houseNo = '',
    this.street = '',
    this.area = '',
    this.city = '',
    required this.fullAddress,
    this.latitude,
    this.longitude,
  });

  factory DeliveryAddressModel.fromJson(Map<String, dynamic> json) {
    return DeliveryAddressModel(
      id: (json['id'] ?? '').toString(),
      label: (json['label'] ?? 'Home').toString(),
      houseNo: (json['houseNo'] ?? '').toString(),
      street: (json['street'] ?? '').toString(),
      area: (json['area'] ?? '').toString(),
      city: (json['city'] ?? '').toString(),
      fullAddress: (json['fullAddress'] ?? '').toString(),
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'houseNo': houseNo,
        'street': street,
        'area': area,
        'city': city,
        'fullAddress': fullAddress,
        'latitude': latitude,
        'longitude': longitude,
      };

  static double? _toDouble(dynamic val) {
    if (val == null || val == '') return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString());
  }
}

class UserProfileModel {
  final String customerId;
  final String firebaseUid;
  final String name;
  final String email;
  final String phone;
  final String defaultAddress;
  final String role; // 'customer' or 'admin' (verified from backend only)
  final bool isActive;
  final DateTime createdAt;
  final int totalOrders;
  final double totalSpending;

  const UserProfileModel({
    required this.customerId,
    required this.firebaseUid,
    required this.name,
    required this.email,
    required this.phone,
    this.defaultAddress = '',
    this.role = 'customer',
    this.isActive = true,
    required this.createdAt,
    this.totalOrders = 0,
    this.totalSpending = 0,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      customerId: (json['CustomerID'] ?? json['customerId'] ?? '').toString(),
      firebaseUid: (json['FirebaseUID'] ?? json['firebaseUid'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      email: (json['Email'] ?? json['email'] ?? '').toString(),
      phone: (json['Phone'] ?? json['phone'] ?? '').toString(),
      defaultAddress:
          (json['DefaultAddress'] ?? json['defaultAddress'] ?? '').toString(),
      role: (json['Role'] ?? json['role'] ?? 'customer').toString(),
      isActive: _parseBool(json['IsActive'] ?? json['isActive'], defaultVal: true),
      createdAt:
          DateTime.tryParse((json['CreatedAt'] ?? json['createdAt'] ?? '').toString()) ??
              DateTime.now(),
      totalOrders: _parseInt(json['TotalOrders'] ?? json['totalOrders']),
      totalSpending: _parseDouble(json['TotalSpending'] ?? json['totalSpending']),
    );
  }

  Map<String, dynamic> toJson() => {
        'CustomerID': customerId,
        'FirebaseUID': firebaseUid,
        'Name': name,
        'Email': email,
        'Phone': phone,
        'DefaultAddress': defaultAddress,
        'Role': role,
        'IsActive': isActive,
        'CreatedAt': createdAt.toIso8601String(),
        'TotalOrders': totalOrders,
        'TotalSpending': totalSpending,
      };

  UserProfileModel copyWith({
    String? customerId,
    String? firebaseUid,
    String? name,
    String? email,
    String? phone,
    String? defaultAddress,
    String? role,
    bool? isActive,
    DateTime? createdAt,
    int? totalOrders,
    double? totalSpending,
  }) {
    return UserProfileModel(
      customerId: customerId ?? this.customerId,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      defaultAddress: defaultAddress ?? this.defaultAddress,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      totalOrders: totalOrders ?? this.totalOrders,
      totalSpending: totalSpending ?? this.totalSpending,
    );
  }

  static bool _parseBool(dynamic v, {bool defaultVal = false}) {
    if (v == null) return defaultVal;
    if (v is bool) return v;
    final s = v.toString().toLowerCase().trim();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
    return defaultVal;
  }

  static int _parseInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse((v ?? '0').toString()) ?? 0;
  }

  static double _parseDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse((v ?? '0').toString()) ?? 0;
  }
}
