class CategoryModel {
  final String categoryId;
  final String categoryName;
  final String imageUrl;
  final bool isActive;
  final int sortOrder;

  const CategoryModel({
    required this.categoryId,
    required this.categoryName,
    this.imageUrl = '',
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: (json['CategoryID'] ?? json['categoryId'] ?? '').toString(),
      categoryName:
          (json['CategoryName'] ?? json['categoryName'] ?? '').toString(),
      imageUrl: (json['ImageURL'] ?? json['imageUrl'] ?? '').toString(),
      isActive: _toBool(json['IsActive'] ?? json['isActive'], defaultVal: true),
      sortOrder: _toInt(json['SortOrder'] ?? json['sortOrder']),
    );
  }

  Map<String, dynamic> toJson() => {
        'CategoryID': categoryId,
        'CategoryName': categoryName,
        'ImageURL': imageUrl,
        'IsActive': isActive,
        'SortOrder': sortOrder,
      };

  CategoryModel copyWith({
    String? categoryId,
    String? categoryName,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
  }) {
    return CategoryModel(
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  static bool _toBool(dynamic v, {bool defaultVal = false}) {
    if (v == null) return defaultVal;
    if (v is bool) return v;
    final s = v.toString().toLowerCase().trim();
    return s == 'true' || s == '1' || s == 'yes';
  }

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse((v ?? '0').toString()) ?? 0;
  }
}
