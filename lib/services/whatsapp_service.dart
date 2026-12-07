import 'package:url_launcher/url_launcher.dart';
import '../core/utils/whatsapp_message_builder.dart';
import '../models/order_model.dart';

class WhatsAppService {
  Future<bool> openOrderInWhatsApp({
    required OrderModel order,
    required String restaurantPhone,
    String restaurantName = 'Farhan Foods',
    String currency = 'Rs.',
  }) async {
    final message = WhatsAppMessageBuilder.buildOrderMessage(
      order: order,
      restaurantName: restaurantName,
      currency: currency,
    );
    final uri = WhatsAppMessageBuilder.buildWhatsAppUri(
      restaurantPhone: restaurantPhone,
      message: message,
    );
    return launchUriExternally(uri);
  }

  Future<bool> openSupportChat({
    required String restaurantPhone,
    String restaurantName = 'Farhan Foods',
    String? initialText,
  }) async {
    final uri = WhatsAppMessageBuilder.buildWhatsAppUri(
      restaurantPhone: restaurantPhone,
      message: initialText ??
          'Assalam-o-Alaikum! I have a question regarding $restaurantName.',
    );
    return launchUriExternally(uri);
  }

  Future<bool> openGoogleMaps({
    double? latitude,
    double? longitude,
    String? addressFallback,
  }) async {
    final url = WhatsAppMessageBuilder.googleMapsUrl(
      latitude,
      longitude,
      addressFallback: addressFallback,
    );
    if (url == 'Not provided') return false;
    return launchUriExternally(Uri.parse(url));
  }

  Future<bool> launchUriExternally(Uri uri) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return launched;
    } catch (_) {
      return false;
    }
  }
}
