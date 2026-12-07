class ProductModel {
  final String productId;
  final String name;
  final String description;
  final String category;
  final String imageUrl;
  final double halfPrice;
  final double fullPrice;
  final bool isActive;
  final bool isAvailable;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProductModel({
    required this.productId,
    required this.name,
    required this.description,
    required this.category,
    required this.imageUrl,
    required this.halfPrice,
    required this.fullPrice,
    this.isActive = true,
    this.isAvailable = true,
    this.isFeatured = false,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isOrderable =>
      isActive && isAvailable && (halfPrice > 0 || fullPrice > 0);

  double priceForPortion(String portion) {
    if (portion.toLowerCase() == 'half') {
      return halfPrice > 0 ? halfPrice : fullPrice;
    }
    return fullPrice > 0 ? fullPrice : halfPrice;
  }

  bool hasPortion(String portion) {
    if (portion.toLowerCase() == 'half') return halfPrice > 0;
    return fullPrice > 0;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: (json['ProductID'] ?? json['productId'] ?? '').toString(),
      name: (json['Name'] ?? json['name'] ?? '').toString(),
      description: (json['Description'] ?? json['description'] ?? '').toString(),
      category: (json['Category'] ?? json['category'] ?? 'Desi Food').toString(),
      imageUrl: (json['ImageURL'] ?? json['imageUrl'] ?? '').toString(),
      halfPrice: _toDouble(json['HalfPrice'] ?? json['halfPrice']),
      fullPrice: _toDouble(json['FullPrice'] ?? json['fullPrice']),
      isActive: _toBool(json['IsActive'] ?? json['isActive'], defaultVal: true),
      isAvailable:
          _toBool(json['IsAvailable'] ?? json['isAvailable'], defaultVal: true),
      isFeatured:
          _toBool(json['IsFeatured'] ?? json['isFeatured'], defaultVal: false),
      createdAt:
          DateTime.tryParse((json['CreatedAt'] ?? json['createdAt'] ?? '').toString()) ??
              DateTime.now(),
      updatedAt:
          DateTime.tryParse((json['UpdatedAt'] ?? json['updatedAt'] ?? '').toString()) ??
              DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'ProductID': productId,
        'Name': name,
        'Description': description,
        'Category': category,
        'ImageURL': imageUrl,
        'HalfPrice': halfPrice,
        'FullPrice': fullPrice,
        'IsActive': isActive,
        'IsAvailable': isAvailable,
        'IsFeatured': isFeatured,
        'CreatedAt': createdAt.toIso8601String(),
        'UpdatedAt': updatedAt.toIso8601String(),
      };

  ProductModel copyWith({
    String? productId,
    String? name,
    String? description,
    String? category,
    String? imageUrl,
    double? halfPrice,
    double? fullPrice,
    bool? isActive,
    bool? isAvailable,
    bool? isFeatured,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      halfPrice: halfPrice ?? this.halfPrice,
      fullPrice: fullPrice ?? this.fullPrice,
      isActive: isActive ?? this.isActive,
      isAvailable: isAvailable ?? this.isAvailable,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse((v ?? '0').toString()) ?? 0;
  }

  static bool _toBool(dynamic v, {bool defaultVal = false}) {
    if (v == null) return defaultVal;
    if (v is bool) return v;
    final s = v.toString().toLowerCase().trim();
    if (s == 'true' || s == '1' || s == 'yes') return true;
    if (s == 'false' || s == '0' || s == 'no') return false;
    return defaultVal;
  }
}
