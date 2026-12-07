class RestaurantSettingsModel {
  final String restaurantName;
  final String whatsappNumber;
  final double deliveryFee;
  final String restaurantAddress;
  final String businessHours;
  final String currency;
  final String privacyPolicy;
  final String termsAndConditions;

  const RestaurantSettingsModel({
    this.restaurantName = 'Farhan Foods',
    this.whatsappNumber = '',
    this.deliveryFee = 50,
    this.restaurantAddress = '',
    this.businessHours = '07:00 AM - 11:30 PM',
    this.currency = 'Rs.',
    this.privacyPolicy =
        'Farhan Foods collects your name, email, phone number, and delivery address solely to process and deliver your food orders.',
    this.termsAndConditions =
        'All prices are in Pakistani Rupees (Rs.). Orders are confirmed by the restaurant team after placement.',
  });

  factory RestaurantSettingsModel.fromJson(Map<String, dynamic> json) {
    return RestaurantSettingsModel(
      restaurantName:
          (json['RestaurantName'] ?? json['restaurantName'] ?? 'Farhan Foods')
              .toString(),
      whatsappNumber:
          (json['WhatsAppNumber'] ?? json['whatsappNumber'] ?? '').toString(),
      deliveryFee: _toDouble(json['DeliveryFee'] ?? json['deliveryFee'], fallback: 50),
      restaurantAddress:
          (json['RestaurantAddress'] ?? json['restaurantAddress'] ?? '')
              .toString(),
      businessHours: (json['BusinessHours'] ??
              json['businessHours'] ??
              '07:00 AM - 11:30 PM')
          .toString(),
      currency: (json['Currency'] ?? json['currency'] ?? 'Rs.').toString(),
      privacyPolicy:
          (json['PrivacyPolicy'] ?? json['privacyPolicy'] ?? '').toString(),
      termsAndConditions:
          (json['TermsAndConditions'] ?? json['termsAndConditions'] ?? '')
              .toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'RestaurantName': restaurantName,
        'WhatsAppNumber': whatsappNumber,
        'DeliveryFee': deliveryFee,
        'RestaurantAddress': restaurantAddress,
        'BusinessHours': businessHours,
        'Currency': currency,
        'PrivacyPolicy': privacyPolicy,
        'TermsAndConditions': termsAndConditions,
      };

  static double _toDouble(dynamic v, {double fallback = 0}) {
    if (v is num) return v.toDouble();
    return double.tryParse((v ?? '').toString()) ?? fallback;
  }
}
