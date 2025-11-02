class NotificationResponse {
  final int unreadCount;
  final List<AppNotification> notifications;

  NotificationResponse.fromJson(Map<String, dynamic> json)
      : unreadCount = int.parse(json['unread_count'].toString()), // Fix here
        notifications = (json['notifications'] as List)
            .map((n) => AppNotification.fromJson(n))
            .toList();
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      title: json['title'],
      message: json['message'],
      type: json['type'],
      isRead: json['is_read'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}