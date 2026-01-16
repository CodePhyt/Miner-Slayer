import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
      linux: null,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _initialized = true;
  }

  static void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap if needed
  }

  static Future<void> showThreatAlert({
    required String title,
    required String body,
    String? processName,
  }) async {
    await initialize();

    const androidDetails = AndroidNotificationDetails(
      'threat_alerts',
      'Threat Alerts',
      channelDescription: 'Notifications for detected security threats',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      details,
    );
  }

  static Future<void> showHighRiskThreat({
    required String processName,
    required String reason,
  }) async {
    await showThreatAlert(
      title: '🚨 HIGH RISK THREAT DETECTED',
      body: '$processName\n$reason',
      processName: processName,
    );
  }

  static Future<void> showSuspiciousConnection({
    required String destination,
    required String reason,
  }) async {
    await showThreatAlert(
      title: '⚠️ Suspicious Network Connection',
      body: 'Connection to: $destination\nReason: $reason',
    );
  }

  static Future<void> showCryptoMinerDetected({
    required String processName,
  }) async {
    await showThreatAlert(
      title: '🚨 CRYPTO MINER DETECTED!',
      body: 'Process: $processName\nThis process has been flagged as a crypto-miner by VirusTotal.',
      processName: processName,
    );
  }
}
