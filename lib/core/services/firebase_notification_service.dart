// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:customer/data/models/notification_model.dart';
// import 'notification_service.dart';

// class FirebaseNotificationService {
//   static final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
//       FlutterLocalNotificationsPlugin();

//   static Future<void> initializeLocalNotifications() async {
//     const AndroidInitializationSettings initializationSettingsAndroid =
//         AndroidInitializationSettings('@mipmap/ic_launcher');

//     const InitializationSettings initializationSettings =
//         InitializationSettings(android: initializationSettingsAndroid);

//     await _flutterLocalNotificationsPlugin.initialize(
//       initializationSettings,
//       onDidReceiveNotificationResponse: (details) {
//         final payload = details.payload;
//         if (payload != null) {
//           print('🧭 التنقل إلى: $payload');
//         }
//       },
//     );
//   }

//   static Future<void> showLocalNotification({
//     required String title,
//     required String body,
//     String? payload,
//     Map<String, dynamic>? data,
//   }) async {
//     const AndroidNotificationDetails androidPlatformChannelSpecifics =
//         AndroidNotificationDetails(
//       'default_channel',
//       'Default',
//       channelDescription: 'Default channel for notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       playSound: true,
//     );

//     const NotificationDetails platformChannelSpecifics =
//         NotificationDetails(android: androidPlatformChannelSpecifics);

//     await _flutterLocalNotificationsPlugin.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       title,
//       body,
//       platformChannelSpecifics,
//       payload: payload,
//     );

//     if (data != null) {
//       // إنشاء NotificationData
//       final notificationData = data['data'] != null && data['data'] is Map
//           ? NotificationData.fromJson(Map<String, dynamic>.from(data['data']))
//           : NotificationData.fromJson({});

//       // إنشاء NotificationRouting
//       final notificationRouting = data['routing'] != null && data['routing'] is Map
//           ? NotificationRouting.fromJson(Map<String, dynamic>.from(data['routing']))
//           : NotificationRouting.fromJson({});

//       final notification = AppNotification(
//         id: data['notificationId']?.toString() ??
//             'temp_${DateTime.now().millisecondsSinceEpoch}',
//         title: title,
//         body: body,
//         userId: data['userId']?.toString(),
//         broadcast: data['broadcast'] ?? false,
//         targetGroup: data['targetGroup']?.toString(),
//         type: data['type']?.toString() ?? 'system',
//         data: notificationData,
//         routing: notificationRouting,
//         readBy: [],
//         sentViaFcm: true,
//         createdAt: DateTime.now(),
//         priority: data['priority']?.toString() ?? 'normal',
//         isRead: false,
//         sentViaSms: data['sentViaSms'] ?? false,
//         sentViaEmail: data['sentViaEmail'] ?? false,
//         scheduledFor: null,
//         isScheduled: false,
//         updatedAt: DateTime.now(),
//       );

//       // حفظ الإشعار محليًا
//       await NotificationService().saveNotificationLocally(notification);
//     }
//   }

//   static Future<void> setupNotificationNavigation() async {
//     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//       final route = message.data['routing']?['screen'] ?? '/';
//       print('🧭 التنقل إلى: $route');
//     });
//   }
// }
