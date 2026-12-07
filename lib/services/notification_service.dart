import 'package:firebase_messaging/firebase_messaging.dart';
import '../firebase_options.dart';

class NotificationService {
  final void Function(String orderId)? onOrderNotificationTapped;

  NotificationService({this.onOrderNotificationTapped});

  Future<String?> initializeForAdmin() async {
    if (!DefaultFirebaseOptions.isConfigured) return null;

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }

      // Handle notification tap when app was terminated
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageTap(initialMessage);
      }

      // Handle notification tap when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageTap);

      // Subscribe admin device to the new orders topic as well
      await messaging.subscribeToTopic('farhan_admin_orders');

      return await messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  void _handleMessageTap(RemoteMessage message) {
    final orderId = message.data['orderId']?.toString();
    if (orderId != null && orderId.isNotEmpty) {
      onOrderNotificationTapped?.call(orderId);
    }
  }
}
