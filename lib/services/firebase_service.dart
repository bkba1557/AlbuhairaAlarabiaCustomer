import 'dart:convert';
import 'dart:typed_data';

import 'package:customer/core/constants/app_router.dart';
import 'package:customer/core/services/notification_service.dart';
import 'package:customer/data/models/notification_model.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseNotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  // --------------------- تهيئة الإشعارات المحلية ---------------------
  static Future<void> initializeLocalNotifications() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _flutterLocalNotificationsPlugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        _onNotificationTap(response.payload);
      },
    );
  }

  // --------------------- تهيئة FCM ---------------------
  static Future<void> initializeFCM() async {
    NotificationSettings perm = await _firebaseMessaging.requestPermission(
      alert: true,
      sound: true,
      badge: true,
    );

    print("🔔 Permission Status: ${perm.authorizationStatus}");

    // 🔥 الحصول على Token
    String? token = await _firebaseMessaging.getToken();
    if (token != null) {
      await _saveFCMToken(token);
      print("📱 Token: $token");
    }

    // 🔄 تحديث التوكن — (تم إصلاح الخط هنا)
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      print("🔄 Token Updated: $newToken");
      _saveFCMToken(newToken);
    });

    // 🟦 إشعار في الخلفية
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);

    // 🟩 إشعار في المقدمة
    FirebaseMessaging.onMessage.listen(_onForegroundMessage);

    // 🟧 عند فتح التطبيق من إشعار
    setupNotificationNavigation();
  }

  // --------------------- عرض إشعار محلي ---------------------
  static Future<void> showLocalNotification({
    required String title,
    required String body,
    String? payload,
    Map<String, dynamic>? data,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'default_channel',
      'Default Notifications',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
    );

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      platformDetails,
      payload: payload,
    );

    // حفظ الإشعار
    if (data != null) {
      final notification = AppNotification(
        id: data["notificationId"] ?? "",
        title: title,
        body: body,
        type: data["type"] ?? "system",
        data: NotificationData.fromJson(data),
        routing: NotificationRouting.fromJson(data),
        readBy: [],
        broadcast: false,
        targetGroup: "",
        sentViaFcm: true,
        createdAt: DateTime.now(),
        priority: "normal",
        isRead: false,
        sentViaSms: false,
        sentViaEmail: false,
        updatedAt: DateTime.now(),
        scheduledFor: null,
        isScheduled: false,
      );

      await NotificationService().saveNotificationLocally(notification);
    }
  }

  // --------------------- معالج الخلفية ---------------------
  @pragma('vm:entry-point')
  static Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
    print("📥 إشعار في الخلفية");
    await _showLocalNotification(message);
    await _handleNotificationData(message.data);
  }

  // --------------------- معالج المقدمة ---------------------
  static Future<void> _onForegroundMessage(RemoteMessage message) async {
    print("📩 إشعار في المقدمة");
    await _showLocalNotification(message);
    await _handleNotificationData(message.data);
  }

  // --------------------- عرض الإشعار الأساسي ---------------------
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'main_channel',
        'Main Notifications',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: const RawResourceAndroidNotificationSound('notification'),
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details =
          NotificationDetails(android: androidDetails, iOS: iosDetails);

      await _flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        message.notification?.title ?? "إشعار",
        message.notification?.body ?? "",
        details,
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      print("❌ showLocal Error: $e");
    }
  }

  // --------------------- معالجة بيانات الإشعار ---------------------
  static Future<void> _handleNotificationData(Map<String, dynamic> data) async {
    try {
      // حفظ محلي
      await _saveNotificationLocally(data);

      // تحديث حالة التطبيق
      updateAppState(data);

      // إظهار Snackbar داخل التطبيق
      _showInAppNotification(data);
    } catch (e) {
      print("❌ Error handling data: $e");
    }
  }

  // --------------------- حفظ الإشعار محلياً ---------------------
  static Future<void> _saveNotificationLocally(
      Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> list = prefs.getStringList("notifications") ?? [];

      final item = jsonEncode({
        "id": data["notificationId"] ??
            "temp_${DateTime.now().millisecondsSinceEpoch}",
        "title": data["title"] ?? "إشعار جديد",
        "body": data["body"] ?? "",
        "data": data,
        "timestamp": DateTime.now().toIso8601String(),
        "read": false,
      });

      list.insert(0, item);
      prefs.setStringList("notifications", list);
    } catch (e) {
      print("❌ saveLocal Error: $e");
    }
  }

  // --------------------- تحديث حالة التطبيق ---------------------
  static void updateAppState(Map<String, dynamic> data) {
    print("🔄 تحديث حالة التطبيق: $data");
  }

  // --------------------- إشعار داخل التطبيق ---------------------
  static void _showInAppNotification(Map<String, dynamic> data) {
    if (AppRouter.navigatorKey.currentContext == null) return;

    ScaffoldMessenger.of(AppRouter.navigatorKey.currentContext!).showSnackBar(
      SnackBar(
        content: Text(data["title"] ?? "إشعار"),
        action: SnackBarAction(
          label: "عرض",
          onPressed: () {
            _handleNotificationTap(data);
          },
        ),
      ),
    );
  }

  // --------------------- التنقل من الإشعار ---------------------
  static Future<void> setupNotificationNavigation() async {
    FirebaseMessaging.instance.getInitialMessage().then((msg) {
      if (msg != null) _handleNotificationTap(msg.data);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((msg) {
      _handleNotificationTap(msg.data);
    });
  }

  static void _onNotificationTap(String? payload) {
    if (payload == null) return;
    final data = jsonDecode(payload);
    _handleNotificationTap(data);
  }

  static Future<void> _handleNotificationTap(Map<String, dynamic> data) async {
    print("🧭 التنقل من الإشعار: $data");

    final route = data["screen"] ?? "/notifications";
    await AppRouter.navigateTo(route);
  }

  // --------------------- حفظ التوكن ---------------------
  static Future<void> _saveFCMToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString("fcm_token", token);

      // إرسال للسيرفر
      await _sendTokenToServer(token);
    } catch (e) {
      print("❌ saveToken Error: $e");
    }
  }

  static Future<void> _sendTokenToServer(String token) async {
    try {
      final res = await http.post(
        Uri.parse(
            "https://back-end-2222222222222222222.onrender.com/api/users/fcm-token"),
        body: jsonEncode({"fcmToken": token}),
        headers: {"Content-Type": "application/json"},
      );

      print("📡 Token Sent: ${res.statusCode}");
    } catch (e) {
      print("❌ sendToken Error: $e");
    }
  }
}
