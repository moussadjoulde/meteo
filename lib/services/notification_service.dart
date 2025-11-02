import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ma_meteo/models/notification.dart';
import 'package:ma_meteo/providers/auth_provider.dart';

class NotificationService {
  static const String _baseUrl = 'http://10.0.2.2:8001';

  Future<NotificationResponse> getNotifications(String token) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('Notification API Response: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        return NotificationResponse.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode}');
      }
    } catch (e) {
      print('Error in getNotifications: $e');
      throw Exception('Failed to load notifications: $e');
    }
  }

  Future<bool> markAsRead(String token) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/notifications/mark-read'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    return response.statusCode == 200;
  }
}

class NotificationResponse {
  final int unreadCount;
  final List<AppNotification> notifications;

  NotificationResponse({required this.unreadCount, required this.notifications});

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      unreadCount: json['unread_count'],
      notifications: (json['notifications'] as List)
          .map((n) => AppNotification.fromJson(n))
          .toList(),
    );
  }
}