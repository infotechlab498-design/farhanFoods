import '../../models/order_model.dart';
import 'currency_formatter.dart';

class WhatsAppMessageBuilder {
  WhatsAppMessageBuilder._();

  static String googleMapsUrl(double? latitude, double? longitude, {String? addressFallback}) {
    if (latitude != null && longitude != null && (latitude != 0 || longitude != 0)) {
      return 'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
    }
    if (addressFallback != null && addressFallback.trim().isNotEmpty) {
      final encoded = Uri.encodeComponent(addressFallback.trim());
      return 'https://www.google.com/maps/search/?api=1&query=$encoded';
    }
    return 'Not provided';
  }

  static String buildOrderMessage({
    required OrderModel order,
    String restaurantName = 'Farhan Foods',
    String currency = 'Rs.',
  }) {
    final buffer = StringBuffer();
    buffer.writeln('Assalam-o-Alaikum!');
    buffer.writeln('');
    buffer.writeln('I would like to place an order from $restaurantName.');
    buffer.writeln('');
    buffer.writeln('Order ID: ${order.orderId}');
    buffer.writeln('');
    buffer.writeln('Items:');
    for (var i = 0; i < order.items.length; i++) {
      final item = order.items[i];
      buffer.writeln(
        '${i + 1}. ${item.productNameSnapshot} — ${item.portion} — Qty ${item.quantity} (Unit ${CurrencyFormatter.format(item.unitPrice, currency: currency)}) — ${CurrencyFormatter.format(item.itemTotal, currency: currency)}',
      );
    }
    buffer.writeln('');
    buffer.writeln('Subtotal: ${CurrencyFormatter.format(order.subtotal, currency: currency)}');
    buffer.writeln('Delivery Fee: ${CurrencyFormatter.format(order.deliveryFee, currency: currency)}');
    buffer.writeln('Total: ${CurrencyFormatter.format(order.total, currency: currency)}');
    buffer.writeln('');
    buffer.writeln('Customer: ${order.customerName}');
    buffer.writeln('Phone: ${order.customerPhone}');
    buffer.writeln('Delivery Address: ${order.deliveryAddress}');
    buffer.writeln('');
    buffer.writeln('Location:');
    buffer.writeln(
      googleMapsUrl(
        order.latitude,
        order.longitude,
        addressFallback: order.deliveryAddress,
      ),
    );
    buffer.writeln('');
    buffer.writeln('Please confirm my order.');
    buffer.writeln('');
    buffer.write('Thank you.');

    return buffer.toString();
  }

  static Uri buildWhatsAppUri({
    required String restaurantPhone,
    required String message,
  }) {
    final normalized = CurrencyFormatter.normalizePakistanPhoneForWhatsApp(restaurantPhone);
    final encoded = Uri.encodeComponent(message);
    return Uri.parse('https://wa.me/$normalized?text=$encoded');
  }
}
