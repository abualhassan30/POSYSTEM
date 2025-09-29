import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions
    await _requestPermissions();
  }

  static Future<void> _requestPermissions() async {
    await Permission.notification.request();
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    print('Notification tapped: ${response.payload}');
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'purchase_order_channel',
      'Purchase Order Notifications',
      channelDescription: 'Notifications for purchase order activities',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  static Future<void> showPORequestNotification({
    required String poId,
    required String itemName,
    required String requesterName,
  }) async {
    await showNotification(
      id: poId.hashCode,
      title: 'New PO Request',
      body: '$requesterName requested PO for $itemName',
      payload: 'po_request:$poId',
    );
  }

  static Future<void> showPOApprovalNotification({
    required String poId,
    required String itemName,
    required String approverName,
    required bool isApproved,
  }) async {
    await showNotification(
      id: poId.hashCode + 1,
      title: isApproved ? 'PO Approved' : 'PO Rejected',
      body: isApproved
          ? '$approverName approved PO for $itemName'
          : '$approverName rejected PO for $itemName',
      payload: 'po_approval:$poId',
    );
  }

  static Future<void> showPOStatusChangeNotification({
    required String poId,
    required String itemName,
    required String newStatus,
  }) async {
    await showNotification(
      id: poId.hashCode + 2,
      title: 'PO Status Changed',
      body: 'PO for $itemName status changed to $newStatus',
      payload: 'po_status:$poId',
    );
  }

  static Future<void> showPriceVarianceNotification({
    required String poId,
    required String itemName,
    required double variance,
    required bool isHigh,
  }) async {
    await showNotification(
      id: poId.hashCode + 3,
      title: isHigh ? 'High Price Variance' : 'Price Variance Alert',
      body: 'PO for $itemName has ${isHigh ? 'high' : 'low'} price variance: ${variance.toStringAsFixed(2)}%',
      payload: 'price_variance:$poId',
    );
  }

  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
  }

  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }
}
