enum AppNotificationType {
  priceAlert,
  offerReceived,
  orderStatusUpdate,
  weatherAdvisory,
  schemeDeadline,
}

class AppNotificationItem {
  final String id;
  final String title;
  final String body;
  final AppNotificationType type;
  final DateTime receivedAt;
  final bool isRead;
  final String? deepLinkRoute;

  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.receivedAt,
    this.isRead = false,
    this.deepLinkRoute,
  });

  AppNotificationItem copyWith({bool? isRead}) {
    return AppNotificationItem(
      id: id,
      title: title,
      body: body,
      type: type,
      receivedAt: receivedAt,
      isRead: isRead ?? this.isRead,
      deepLinkRoute: deepLinkRoute,
    );
  }
}

/// Abstract notification contract ready for FCM (Firebase Cloud Messaging)
/// and Apple APNs (Apple Push Notification service).
abstract class NotificationService {
  Future<void> initialize();
  Future<String?> getDeviceToken();
  Future<List<AppNotificationItem>> getNotifications();
  Future<void> markAsRead(String notificationId);
}

class MockNotificationService implements NotificationService {
  final List<AppNotificationItem> _notifications = [
    AppNotificationItem(
      id: 'notif-01',
      title: 'Counter-Offer Received',
      body: 'Kisan Agro Traders revised offer to ₹2,750/qtl for your Sharbati Wheat.',
      type: AppNotificationType.offerReceived,
      receivedAt: DateTime.now().subtract(const Duration(hours: 1)),
      deepLinkRoute: '/market/listing/lst-101',
    ),
    AppNotificationItem(
      id: 'notif-02',
      title: 'Mandi Price Advisory',
      body: 'Wheat modal price in Anand mandi rose by ₹40 today.',
      type: AppNotificationType.priceAlert,
      receivedAt: DateTime.now().subtract(const Duration(hours: 5)),
      deepLinkRoute: '/farmer/market',
    ),
  ];

  @override
  Future<void> initialize() async {}

  @override
  Future<String?> getDeviceToken() async {
    return 'MOCK-FCM-TOKEN-XYZ-8812';
  }

  @override
  Future<List<AppNotificationItem>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_notifications);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx != -1) {
      _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    }
  }
}
