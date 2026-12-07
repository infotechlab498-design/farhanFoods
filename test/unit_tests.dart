import 'package:flutter_test/flutter_test.dart';
import 'package:farhan_foods/core/constants/app_constants.dart';
import 'package:farhan_foods/core/utils/currency_formatter.dart';
import 'package:farhan_foods/core/utils/validators.dart';
import 'package:farhan_foods/core/utils/whatsapp_message_builder.dart';
import 'package:farhan_foods/models/cart_item_model.dart';
import 'package:farhan_foods/models/order_item_model.dart';
import 'package:farhan_foods/models/order_model.dart';
import 'package:farhan_foods/models/product_model.dart';

void main() {
  group('CurrencyFormatter', () {
    test('formats PKR currency amounts cleanly', () {
      expect(CurrencyFormatter.format(600), 'Rs. 600');
      expect(CurrencyFormatter.format(1000), 'Rs. 1,000');
      expect(CurrencyFormatter.formatRange(180, 300), 'Rs. 180 - 300');
      expect(CurrencyFormatter.formatRange(0, 0), 'Price TBD');
    });

    test('normalizes Pakistani local phone numbers to 92 format', () {
      expect(
        CurrencyFormatter.normalizePakistanPhoneForWhatsApp('03001234567'),
        '923001234567',
      );
      expect(
        CurrencyFormatter.normalizePakistanPhoneForWhatsApp('+92 300-1234567'),
        '923001234567',
      );
      expect(
        CurrencyFormatter.normalizePakistanPhoneForWhatsApp('923001234567'),
        '923001234567',
      );
    });
  });

  group('AppValidators', () {
    test('validates email, phone, and password', () {
      expect(AppValidators.email('customer@farhanfoods.pk'), isNull);
      expect(AppValidators.email('invalid-email'), isNotNull);

      expect(AppValidators.phone('03001234567'), isNull);
      expect(AppValidators.phone('123'), isNotNull);

      expect(AppValidators.password('123456'), isNull);
      expect(AppValidators.password('123'), isNotNull);
      expect(AppValidators.confirmPassword('123456', '123456'), isNull);
      expect(AppValidators.confirmPassword('654321', '123456'), isNotNull);
    });
  });

  group('ProductModel & CartItemModel', () {
    final kofta = ProductModel(
      productId: 'PROD-1003',
      name: 'Kofta Chany',
      description: 'Traditional spiced meatballs with chickpeas',
      category: 'Curry',
      imageUrl: '',
      halfPrice: 180,
      fullPrice: 300,
      isActive: true,
      isAvailable: true,
      isFeatured: true,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );

    test('returns dynamic Half and Full prices and computes cart line total', () {
      expect(kofta.priceForPortion(AppConstants.portionHalf), 180);
      expect(kofta.priceForPortion(AppConstants.portionFull), 300);

      final cartItem = CartItemModel(
        product: kofta,
        portion: AppConstants.portionFull,
        quantity: 2,
      );
      expect(cartItem.unitPrice, 300);
      expect(cartItem.itemTotal, 600);
    });

    test('unavailable or zero-priced product is not orderable', () {
      final achaar = kofta.copyWith(halfPrice: 0, fullPrice: 0, isAvailable: false);
      expect(achaar.isOrderable, isFalse);
    });
  });

  group('WhatsAppMessageBuilder', () {
    test('builds complete formatted WhatsApp message and wa.me URI', () {
      final order = OrderModel(
        orderId: 'FF-10025',
        customerId: 'CUST-1001',
        customerName: 'Usama Mudassar',
        customerPhone: '03001234567',
        orderDate: DateTime(2026, 12, 7, 11, 30),
        deliveryAddress: 'House 10, Street 5, Rawalpindi',
        latitude: 33.6844,
        longitude: 73.0479,
        subtotal: 750,
        deliveryFee: 50,
        total: 800,
        status: AppConstants.statusPending,
        whatsappConfirmationStatus: AppConstants.whatsappNotSent,
        items: const [
          OrderItemModel(
            orderItemId: 'FF-10025-ITEM-1',
            orderId: 'FF-10025',
            productId: 'PROD-1003',
            productNameSnapshot: 'Kofta Chany',
            portion: 'Full',
            quantity: 2,
            unitPrice: 300,
            itemTotal: 600,
          ),
          OrderItemModel(
            orderItemId: 'FF-10025-ITEM-2',
            orderId: 'FF-10025',
            productId: 'PROD-1007',
            productNameSnapshot: 'Daal Chawal',
            portion: 'Half',
            quantity: 1,
            unitPrice: 150,
            itemTotal: 150,
          ),
        ],
        createdAt: DateTime(2026, 12, 7, 11, 30),
        updatedAt: DateTime(2026, 12, 7, 11, 30),
      );

      final msg = WhatsAppMessageBuilder.buildOrderMessage(order: order);
      expect(msg, contains('Order ID: FF-10025'));
      expect(msg, contains('Kofta Chany — Full — Qty 2'));
      expect(msg, contains('Total: Rs. 800'));
      expect(msg, contains('https://www.google.com/maps/search/?api=1&query=33.6844,73.0479'));

      final uri = WhatsAppMessageBuilder.buildWhatsAppUri(
        restaurantPhone: '03009876543',
        message: msg,
      );
      expect(uri.toString(), startsWith('https://wa.me/923009876543?text='));
    });
  });
}
