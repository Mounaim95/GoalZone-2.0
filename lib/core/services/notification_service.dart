import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  Future<void> initialize() async {
    if (Firebase.apps.isEmpty) return;
    try {
      final fcm = FirebaseMessaging.instance;
      await fcm.requestPermission(alert: true, badge: true, sound: true);

      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings();
      await _local.initialize(const InitializationSettings(android: android, iOS: ios));

      FirebaseMessaging.onMessage.listen(_onForeground);
      FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);
    } catch (e) {
      // Firebase not configured — skip
    }
  }

  void _onForeground(RemoteMessage message) {
    _showLocal(
      title: message.notification?.title ?? 'GoalZone',
      body: message.notification?.body ?? '',
    );
  }

  void _onOpened(RemoteMessage message) {
    // Navigate based on data payload in future
  }

  Future<void> _showLocal({required String title, required String body}) async {
    const android = AndroidNotificationDetails(
      'goalzone_channel',
      'GoalZone',
      channelDescription: 'نتائج مباشرة، أهداف، أخبار',
      importance: Importance.high,
      priority: Priority.high,
    );
    await _local.show(0, title, body, const NotificationDetails(android: android));
  }

  Future<String?> getToken() async {
    if (Firebase.apps.isEmpty) return null;
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  /// Subscribe to topics (e.g. league_39, team_50)
  Future<void> subscribe(String topic) async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseMessaging.instance.subscribeToTopic(topic);
    } catch (_) {}
  }

  Future<void> unsubscribe(String topic) async {
    if (Firebase.apps.isEmpty) return;
    try {
      await FirebaseMessaging.instance.unsubscribeFromTopic(topic);
    } catch (_) {}
  }
}

/// Email service placeholder (Cloud Functions / SendGrid in production)
class EmailService {
  /// Send welcome email after registration
  static Future<void> sendWelcome(String email, String name) async {
    // Production: call Cloud Function that uses SendGrid / Firebase Extensions
    // For now: no-op with log
    // ignore: avoid_print
    print('[EmailService] Welcome email queued for $email ($name)');
  }

  /// Password reset is handled by Firebase Auth sendPasswordResetEmail
  static Future<void> sendSupportReceipt(String email, int amount, String type) async {
    // ignore: avoid_print
    print('[EmailService] Support receipt: $email — $amount DH ($type)');
  }
}
