// // presentation/providers/notification_provider.dart
// import 'dart:convert';
// import 'package:customer/core/services/notification_service.dart';
// import 'package:customer/core/services/storage_service.dart';
// import 'package:customer/data/models/notification_model.dart';
// import 'package:customer/data/models/user_model.dart';
// import 'package:flutter/foundation.dart';

// class NotificationProvider with ChangeNotifier {
//   final NotificationService _notificationService = NotificationService();
//   final StorageService _storageService = StorageService();

//   List<AppNotification> _notifications = [];
//   List<AppNotification> _unreadNotifications = [];
//   AppNotification? _selectedNotification;
//   bool _isLoading = false;
//   String _error = '';
//   int _unreadCount = 0;
//   String? _currentUserId;
//   UserModel? _currentUser;

//   List<AppNotification> get notifications => _notifications;
//   List<AppNotification> get unreadNotifications => _unreadNotifications;
//   AppNotification? get selectedNotification => _selectedNotification;
//   bool get isLoading => _isLoading;
//   String get error => _error;
//   int get unreadCount => _unreadCount;
//   String? get currentUserId => _currentUserId;

//   NotificationProvider() {
//     _initializeUserData();
//   }

//   // تهيئة بيانات المستخدم
//   Future<void> _initializeUserData() async {
//     await _loadCurrentUserId();
//     await _loadCurrentUser();
//   }

//   // جلب ID المستخدم من التخزين المحلي
//   Future<void> _loadCurrentUserId() async {
//     try {
//       _currentUserId = await _storageService.getString('user_id');
//       if (_currentUserId == null) {
//         // محاولة جلب ID من بيانات المستخدم المخزنة
//         final userJson = await _storageService.getString('current_user');
//         if (userJson != null) {
//           final userData = json.decode(userJson);
//           _currentUserId = userData['_id']?.toString() ?? userData['id']?.toString();
//         }
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ خطأ في جلب user_id: $e');
//       }
//     }
//   }

//   // جلب بيانات المستخدم الكاملة
//   Future<void> _loadCurrentUser() async {
//     try {
//       final userJson = await _storageService.getString('current_user');
//       if (userJson != null) {
//         final userData = json.decode(userJson);
//         _currentUser = UserModel.fromJson(userData);
//         // تأكيد وجود _currentUserId
//         _currentUserId ??= _currentUser?.id;
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ خطأ في جلب current_user: $e');
//       }
//     }
//   }

//   // تحديث بيانات المستخدم الحالي
//   void updateCurrentUser(UserModel user) {
//     _currentUser = user;
//     _currentUserId = user.id;
//     _updateUnreadCount();
//     notifyListeners();
//   }

//   // جلب إشعارات المستخدم من الخادم
//   Future<void> loadNotifications() async {
//     // التحقق من وجود user_id قبل جلب الإشعارات
//     if (_currentUserId == null) {
//       await _initializeUserData();
//     }

//     _isLoading = true;
//     _error = '';
//     notifyListeners();

//     try {
//       // تحديث: استخدم repository بدلاً من service
//       // أو تأكد أن service يستخدم repository الصحيح
//       _notifications = await _notificationService.getUserNotifications();
//       _updateUnreadCount();
//       _isLoading = false;
//       notifyListeners();
//     } catch (e) {
//       _isLoading = false;
//       _error = 'فشل في جلب الإشعارات: ${e.toString()}';
//       notifyListeners();
//       if (kDebugMode) {
//         print('❌ خطأ في loadNotifications: $e');
//       }
//     }
//   }

//   // جلب إحصائيات الإشعارات
//   Future<void> loadNotificationStats() async {
//     if (_currentUserId == null) {
//       await _initializeUserData();
//     }

//     try {
//       // تحديث: استخدام repository أو service الصحيح
//       final stats = await _notificationService.getNotificationStats();
//       _unreadCount = stats['unread'] ?? 0;
//       notifyListeners();
//     } catch (e) {
//       _error = 'فشل في جلب الإحصائيات: ${e.toString()}';
//       notifyListeners();
//     }
//   }

//   // التحقق من وجود ID المستخدم
//   bool get _hasValidUserId {
//     return _currentUserId != null && _currentUserId!.isNotEmpty;
//   }

//   // تحديد إشعار كمقروء
//   Future<void> markAsRead(String notificationId) async {
//     if (!_hasValidUserId) {
//       _error = 'لا يمكن تحديد الإشعار كمقروء - المستخدم غير معروف';
//       notifyListeners();
//       return;
//     }

//     try {
//       await _notificationService.markAsRead(notificationId);

//       // تحديث القائمة المحلية
//       final index = _notifications.indexWhere((n) => n.id == notificationId);
//       if (index != -1) {
//         final notification = _notifications[index];

//         // إنشاء نسخة جديدة من الإشعار مع تحديث readBy
//         final updatedNotification = AppNotification(
//           id: notification.id,
//           title: notification.title,
//           body: notification.body,
//           userId: notification.userId,
//           broadcast: notification.broadcast,
//           targetGroup: notification.targetGroup,
//           type: notification.type,
//           data: notification.data,
//           routing: notification.routing,
//           readBy: [...notification.readBy, _currentUserId!],
//           sentViaFcm: notification.sentViaFcm,
//           createdAt: notification.createdAt,
//           expiresAt: notification.expiresAt,
//           priority: notification.priority,
//           isRead: true, // تحديث حالة القراءة
//           sentViaSms: notification.sentViaSms,
//           sentViaEmail: notification.sentViaEmail,
//           scheduledFor: notification.scheduledFor,
//           isScheduled: notification.isScheduled,
//           updatedAt: notification.updatedAt,
//         );

//         _notifications[index] = updatedNotification;
//         _updateUnreadCount();
//         notifyListeners();
//       }
//     } catch (e) {
//       _error = 'فشل في تحديد الإشعار كمقروء: ${e.toString()}';
//       notifyListeners();
//     }
//   }

//   // تحديد جميع الإشعارات كمقروءة
//   Future<void> markAllAsRead() async {
//     if (!_hasValidUserId) {
//       _error = 'لا يمكن تحديد الإشعارات كمقروءة - المستخدم غير معروف';
//       notifyListeners();
//       return;
//     }

//     try {
//       await _notificationService.markAllAsRead();

//       // تحديث القائمة المحلية
//       _notifications = _notifications.map((notification) {
//         if (!notification.readBy.any((id) => id.toString() == _currentUserId)) {
//           return AppNotification(
//             id: notification.id,
//             title: notification.title,
//             body: notification.body,
//             userId: notification.userId,
//             broadcast: notification.broadcast,
//             targetGroup: notification.targetGroup,
//             type: notification.type,
//             data: notification.data,
//             routing: notification.routing,
//             readBy: [...notification.readBy, _currentUserId!],
//             sentViaFcm: notification.sentViaFcm,
//             createdAt: notification.createdAt,
//             expiresAt: notification.expiresAt,
//             priority: notification.priority,
//             isRead: true,
//             sentViaSms: notification.sentViaSms,
//             sentViaEmail: notification.sentViaEmail,
//             scheduledFor: notification.scheduledFor,
//             isScheduled: notification.isScheduled,
//             updatedAt: notification.updatedAt,
//           );
//         }
//         return notification;
//       }).toList();

//       _updateUnreadCount();
//       notifyListeners();
//     } catch (e) {
//       _error = 'فشل في تحديد جميع الإشعارات كمقروءة: ${e.toString()}';
//       notifyListeners();
//     }
//   }

//   // حذف إشعار
//   Future<void> deleteNotification(String notificationId) async {
//     try {
//       await _notificationService.deleteNotification(notificationId);

//       // تحديث القائمة المحلية
//       _notifications.removeWhere((n) => n.id == notificationId);
//       if (_selectedNotification?.id == notificationId) {
//         _selectedNotification = null;
//       }
//       _updateUnreadCount();
//       notifyListeners();
//     } catch (e) {
//       _error = 'فشل في حذف الإشعار: ${e.toString()}';
//       notifyListeners();
//     }
//   }

//   // تحديث عدد الإشعارات غير المقروءة
//   void _updateUnreadCount() {
//     if (!_hasValidUserId) {
//       _unreadCount = 0;
//       _unreadNotifications = [];
//       return;
//     }

//     _unreadNotifications = _notifications.where((notification) {
//       // التحقق من أن userId الحالي ليس في قائمة القراءة
//       return !notification.readBy.any((id) => id.toString() == _currentUserId);
//     }).toList();

//     _unreadCount = _unreadNotifications.length;
//   }

//   // دالة مساعدة للتحقق من قراءة إشعار
//   bool isNotificationRead(AppNotification notification) {
//     if (!_hasValidUserId) return false;
//     return notification.readBy.any((id) => id.toString() == _currentUserId);
//   }

//   // دالة مساعدة للحصول على قائمة الإشعارات غير المقروءة فقط
//   List<AppNotification> getUnreadNotifications() {
//     if (!_hasValidUserId) return [];
//     return _notifications.where((n) => !n.readBy.any((id) => id.toString() == _currentUserId)).toList();
//   }

//   // دالة مساعدة للحصول على قائمة الإشعارات المقروءة فقط
//   List<AppNotification> getReadNotifications() {
//     if (!_hasValidUserId) return _notifications;
//     return _notifications.where((n) => n.readBy.any((id) => id.toString() == _currentUserId)).toList();
//   }

//   // إضافة إشعار جديد (للاستخدام مع FCM)
//   void addNotification(AppNotification notification) {
//     _notifications.insert(0, notification);
//     _updateUnreadCount();
//     notifyListeners();
//   }

//   // إضافة إشعارات متعددة
//   void addNotifications(List<AppNotification> notifications) {
//     _notifications.insertAll(0, notifications);
//     _updateUnreadCount();
//     notifyListeners();
//   }

//   // تحديد إشعار محدد
//   void setSelectedNotification(AppNotification notification) {
//     _selectedNotification = notification;
//     notifyListeners();
//   }

//   // تحديث إشعار محدد
//   void updateNotification(String notificationId, AppNotification updatedNotification) {
//     final index = _notifications.indexWhere((n) => n.id == notificationId);
//     if (index != -1) {
//       _notifications[index] = updatedNotification;
//       _updateUnreadCount();
//       notifyListeners();
//     }
//   }

//   // مسح الخطأ
//   void clearError() {
//     _error = '';
//     notifyListeners();
//   }

//   // مسح جميع الإشعارات
//   void clearNotifications() {
//     _notifications = [];
//     _unreadNotifications = [];
//     _unreadCount = 0;
//     notifyListeners();
//   }

//   // تصفية الإشعارات حسب النوع
//   List<AppNotification> filterNotificationsByType(String type) {
//     return _notifications.where((n) => n.type == type).toList();
//   }

//   // تصفية الإشعارات حسب الأولوية
//   List<AppNotification> filterNotificationsByPriority(String priority) {
//     return _notifications.where((n) => n.priority == priority).toList();
//   }

//   // البحث في الإشعارات
//   List<AppNotification> searchNotifications(String query) {
//     if (query.isEmpty) return _notifications;

//     final lowercaseQuery = query.toLowerCase();
//     return _notifications.where((notification) {
//       return notification.title.toLowerCase().contains(lowercaseQuery) ||
//              notification.body.toLowerCase().contains(lowercaseQuery);
//     }).toList();
//   }

//   // تحديث الإشعارات تلقائياً
//   Future<void> refreshNotifications() async {
//     await loadNotifications();
//     await loadNotificationStats();
//   }

//   // إعادة تعيين البيانات (للتسجيل الخروج)
//   void reset() {
//     _notifications = [];
//     _unreadNotifications = [];
//     _selectedNotification = null;
//     _isLoading = false;
//     _error = '';
//     _unreadCount = 0;
//     _currentUserId = null;
//     _currentUser = null;
//     notifyListeners();
//   }

//   // تحميل البيانات عند تسجيل الدخول
//   Future<void> initializeForUser(String userId, UserModel? user) async {
//     _currentUserId = userId;
//     _currentUser = user;
//     await loadNotifications();
//     await loadNotificationStats();
//   }
// }

// // إضافة extension لـ copyWith لـ AppNotification
// extension AppNotificationCopyWith on AppNotification {
//   AppNotification copyWith({
//     String? id,
//     String? title,
//     String? body,
//     String? userId,
//     bool? broadcast,
//     String? targetGroup,
//     String? type,
//     NotificationData? data,
//     NotificationRouting? routing,
//     List<dynamic>? readBy,
//     bool? sentViaFcm,
//     DateTime? createdAt,
//     DateTime? expiresAt,
//     String? priority,
//     bool? isRead,
//     bool? sentViaSms,
//     bool? sentViaEmail,
//     DateTime? scheduledFor,
//     bool? isScheduled,
//     DateTime? updatedAt,
//   }) {
//     return AppNotification(
//       id: id ?? this.id,
//       title: title ?? this.title,
//       body: body ?? this.body,
//       userId: userId ?? this.userId,
//       broadcast: broadcast ?? this.broadcast,
//       targetGroup: targetGroup ?? this.targetGroup,
//       type: type ?? this.type,
//       data: data ?? this.data,
//       routing: routing ?? this.routing,
//       readBy: readBy ?? this.readBy,
//       sentViaFcm: sentViaFcm ?? this.sentViaFcm,
//       createdAt: createdAt ?? this.createdAt,
//       expiresAt: expiresAt ?? this.expiresAt,
//       priority: priority ?? this.priority,
//       isRead: isRead ?? this.isRead,
//       sentViaSms: sentViaSms ?? this.sentViaSms,
//       sentViaEmail: sentViaEmail ?? this.sentViaEmail,
//       scheduledFor: scheduledFor ?? this.scheduledFor,
//       isScheduled: isScheduled ?? this.isScheduled,
//       updatedAt: updatedAt ?? this.updatedAt,
//     );
//   }
// }

// presentation/providers/notification_provider.dart
import 'dart:async';
import 'dart:convert';
import 'package:customer/core/services/notification_service.dart';
import 'package:customer/core/services/storage_service.dart';
import 'package:customer/data/models/notification_model.dart';
import 'package:customer/data/models/user_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class NotificationProvider with ChangeNotifier, WidgetsBindingObserver {
  final NotificationService _notificationService = NotificationService();
  final StorageService _storageService = StorageService();
  // final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final AudioPlayer _audioPlayer = AudioPlayer();

  List<AppNotification> _notifications = [];
  List<AppNotification> _unreadNotifications = [];
  AppNotification? _selectedNotification;
  bool _isLoading = false;
  String _error = '';
  int _unreadCount = 0;
  String? _currentUserId;
  UserModel? _currentUser;
  StreamSubscription? _fcmSubscription;
  bool _isMuted = false;

  List<AppNotification> get notifications => _notifications;
  List<AppNotification> get unreadNotifications => _unreadNotifications;
  AppNotification? get selectedNotification => _selectedNotification;
  bool get isLoading => _isLoading;
  String get error => _error;
  int get unreadCount => _unreadCount;
  String? get currentUserId => _currentUserId;
  bool get isMuted => _isMuted;

  // NotificationProvider() {
  //   _initializeUserData();
  //   _setupFCMListener();
  //   _loadNotificationSettings();
  //   WidgetsBinding.instance.addObserver(this);
  // }

  NotificationProvider() {
    _initializeUserData();
    _loadNotificationSettings();

    if (!kIsWeb) {
      _setupFCMListener(); // 🔥 Mobile فقط
      WidgetsBinding.instance.addObserver(this);
    }
  }

  @override
  void dispose() {
    _fcmSubscription?.cancel();
    _audioPlayer.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // تحميل إعدادات الإشعارات
  Future<void> _loadNotificationSettings() async {
    try {
      final muted = await _storageService.getString('notifications_muted');
      _isMuted = muted == 'true';
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ خطأ في تحميل إعدادات الإشعارات: $e');
      }
    }
  }

  // تبديل كتم الإشعارات
  Future<void> toggleMute() async {
    _isMuted = !_isMuted;
    await _storageService.setString('notifications_muted', _isMuted.toString());
    notifyListeners();
  }

  // تهيئة بيانات المستخدم
  Future<void> _initializeUserData() async {
    await _loadCurrentUserId();
    await _loadCurrentUser();
  }

  // جلب ID المستخدم من التخزين المحلي
  Future<void> _loadCurrentUserId() async {
    try {
      _currentUserId = await _storageService.getString('user_id');
      if (_currentUserId == null) {
        // محاولة جلب ID من بيانات المستخدم المخزنة
        final userJson = await _storageService.getString('current_user');
        if (userJson != null) {
          final userData = json.decode(userJson);
          _currentUserId =
              userData['_id']?.toString() ?? userData['id']?.toString();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في جلب user_id: $e');
      }
    }
  }

  // جلب بيانات المستخدم الكاملة
  Future<void> _loadCurrentUser() async {
    try {
      final userJson = await _storageService.getString('current_user');
      if (userJson != null) {
        final userData = json.decode(userJson);
        _currentUser = UserModel.fromJson(userData);
        // تأكيد وجود _currentUserId
        _currentUserId ??= _currentUser?.id;
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ خطأ في جلب current_user: $e');
      }
    }
  }

  // إعداد استماع لإشعارات FCM
  // void _setupFCMListener() {
  //   try {
  //     print('🔔 إعداد استماع لإشعارات FCM...');

  //     // الاستماع للإشعارات في الواجهة الأمامية
  //     _fcmSubscription =
  //         FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //       print('📨 تم استقبال إشعار جديد في الواجهة الأمامية');
  //       _handleIncomingNotification(message);
  //     });

  //     // الاستماع للإشعارات عند فتح التطبيق
  //     FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //       print('📱 تم فتح التطبيق عبر إشعار');
  //       _handleNotificationTap(message);
  //     });

  //     // الحصول على الإشعار الأول عند بدء التشغيل
  //     FirebaseMessaging.instance
  //         .getInitialMessage()
  //         .then((RemoteMessage? message) {
  //       if (message != null) {
  //         print('🚀 إشعار عند بدء التشغيل');
  //         _handleNotificationTap(message);
  //       }
  //     });

  //     print('✅ تم إعداد استماع FCM بنجاح');
  //   } catch (e) {
  //     print('❌ خطأ في إعداد استماع FCM: $e');
  //   }
  // }

  void _setupFCMListener() {
    if (kIsWeb) return; // 🔥 حماية صريحة

    try {
      _fcmSubscription =
          FirebaseMessaging.onMessage.listen(_handleIncomingNotification);

      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) {
          _handleNotificationTap(message);
        }
      });
    } catch (e) {
      debugPrint('FCM init error: $e');
    }
  }

  // معالجة الإشعار الوارد
  Future<void> _handleIncomingNotification(RemoteMessage message) async {
    try {
      print('🎯 معالجة الإشعار الوارد...');
      print('📄 بيانات الإشعار: ${message.data}');
      print(
          '📄 إشعار: ${message.notification?.title} - ${message.notification?.body}');

      // تشغيل صوت الإشعار (إذا لم يكن مكتوماً)
      if (!_isMuted) {
        await _playNotificationSound();
      }

      // تحويل بيانات الإشعار إلى AppNotification
      final notification = _convertRemoteMessageToAppNotification(message);

      if (notification != null) {
        // إضافة الإشعار الجديد إلى القائمة
        addNotification(notification);

        // عرض تنبيه محلي
        _showLocalNotification(notification);

        print('✅ تمت معالجة الإشعار الجديد: ${notification.title}');
      }
    } catch (e) {
      print('❌ خطأ في معالجة الإشعار الوارد: $e');
    }
  }

  // تحويل RemoteMessage إلى AppNotification
  AppNotification? _convertRemoteMessageToAppNotification(
      RemoteMessage message) {
    try {
      final data = message.data;
      final notificationData = message.notification;

      return AppNotification(
        id: data['notificationId'] ??
            'fcm_${DateTime.now().millisecondsSinceEpoch}',
        title: notificationData?.title ?? data['title'] ?? 'إشعار جديد',
        body: notificationData?.body ?? data['body'] ?? '',
        userId: data['userId'] ?? _currentUserId,
        broadcast: data['broadcast']?.toString().toLowerCase() == 'true',
        targetGroup: data['targetGroup'],
        type: data['type'] ?? 'system',
        data: NotificationData(
          orderId: data['orderId'],
          orderNumber: data['orderNumber'],
          driverId: data['driverId'],
          customerId: data['customerId'],
          chatId: data['chatId'],
          callId: data['callId'],
          amount:
              data['amount'] != null ? double.tryParse(data['amount']!) : null,
          status: data['status'],
          code: data['code'],
        ),
        routing: NotificationRouting(
          screen: data['screen'] ?? '',
          params: data['params'] != null ? json.decode(data['params']!) : {},
          action: data['action'] ?? '',
        ),
        readBy: [],
        sentViaFcm: true,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(Duration(days: 30)),
        priority: data['priority'] ?? 'normal',
        isRead: false,
        sentViaSms: false,
        sentViaEmail: false,
        scheduledFor: null,
        isScheduled: false,
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('❌ خطأ في تحويل RemoteMessage: $e');
      return null;
    }
  }

  Future<void> _playNotificationSound() async {

          if (kIsWeb) return;

    try {
      print('🔊 تشغيل صوت الإشعار...');



      // محاولة استخدام ملف صوت مخصص
      try {
        await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
        print('✅ تم تشغيل الصوت المخصص');
      } catch (e) {
        print('⚠️ فشل تشغيل الصوت المخصص: $e');

        // استخدام صوت النظام الافتراضي
        SystemSound.play(SystemSoundType.click);
        print('✅ تم تشغيل صوت النظام');
      }
    } catch (e) {
      print('❌ خطأ في تشغيل الصوت: $e');
    }
  }

  // عرض تنبيه محلي
  void _showLocalNotification(AppNotification notification) {
    // يمكنك استخدام flutter_local_notifications لعرض الإشعارات المحلية
    // أو استخدام SnackBar للتبليغ في الواجهة

    print('📢 عرض تنبيه: ${notification.title}');
    print('📢 نص التنبيه: ${notification.body}');

    // هنا يمكنك دمج مع flutter_local_notifications
    // أو إرسال event إلى الشاشة الحالية لعرض SnackBar
  }

  // تحديث بيانات المستخدم الحالي
  void updateCurrentUser(UserModel user) {
    _currentUser = user;
    _currentUserId = user.id;
    _updateUnreadCount();
    notifyListeners();
  }

  // جلب إشعارات المستخدم من الخادم
  Future<void> loadNotifications() async {
    // التحقق من وجود user_id قبل جلب الإشعارات
    if (_currentUserId == null) {
      await _initializeUserData();
    }

    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      _notifications = await _notificationService.getUserNotifications();
      _updateUnreadCount();
      _isLoading = false;
      notifyListeners();
      print('✅ تم تحميل ${_notifications.length} إشعار');
    } catch (e) {
      _isLoading = false;
      _error = 'فشل في جلب الإشعارات: ${e.toString()}';
      notifyListeners();
      if (kDebugMode) {
        print('❌ خطأ في loadNotifications: $e');
      }
    }
  }

  // جلب إحصائيات الإشعارات
  Future<void> loadNotificationStats() async {
    if (_currentUserId == null) {
      await _initializeUserData();
    }

    try {
      final stats = await _notificationService.getNotificationStats();
      _unreadCount = stats['unread'] ?? 0;
      notifyListeners();
      print('📊 إحصائيات الإشعارات: $unreadCount غير مقروء');
    } catch (e) {
      _error = 'فشل في جلب الإحصائيات: ${e.toString()}';
      notifyListeners();
    }
  }

  // التحقق من وجود ID المستخدم
  bool get _hasValidUserId {
    return _currentUserId != null && _currentUserId!.isNotEmpty;
  }

  // تحديد إشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    if (!_hasValidUserId) {
      _error = 'لا يمكن تحديد الإشعار كمقروء - المستخدم غير معروف';
      notifyListeners();
      return;
    }

    try {
      await _notificationService.markAsRead(notificationId);

      // تحديث القائمة المحلية
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = _notifications[index];

        // إنشاء نسخة جديدة من الإشعار مع تحديث readBy
        final updatedNotification = AppNotification(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          userId: notification.userId,
          broadcast: notification.broadcast,
          targetGroup: notification.targetGroup,
          type: notification.type,
          data: notification.data,
          routing: notification.routing,
          readBy: [...notification.readBy, _currentUserId!],
          sentViaFcm: notification.sentViaFcm,
          createdAt: notification.createdAt,
          expiresAt: notification.expiresAt,
          priority: notification.priority,
          isRead: true,
          sentViaSms: notification.sentViaSms,
          sentViaEmail: notification.sentViaEmail,
          scheduledFor: notification.scheduledFor,
          isScheduled: notification.isScheduled,
          updatedAt: notification.updatedAt,
        );

        _notifications[index] = updatedNotification;
        _updateUnreadCount();
        notifyListeners();
        print('✅ تم تحديد الإشعار كمقروء: $notificationId');
      }
    } catch (e) {
      _error = 'فشل في تحديد الإشعار كمقروء: ${e.toString()}';
      notifyListeners();
    }
  }

  // تحديد جميع الإشعارات كمقروءة
  Future<void> markAllAsRead() async {
    if (!_hasValidUserId) {
      _error = 'لا يمكن تحديد الإشعارات كمقروءة - المستخدم غير معروف';
      notifyListeners();
      return;
    }

    try {
      await _notificationService.markAllAsRead();

      // تحديث القائمة المحلية
      _notifications = _notifications.map((notification) {
        if (!notification.readBy.any((id) => id.toString() == _currentUserId)) {
          return AppNotification(
            id: notification.id,
            title: notification.title,
            body: notification.body,
            userId: notification.userId,
            broadcast: notification.broadcast,
            targetGroup: notification.targetGroup,
            type: notification.type,
            data: notification.data,
            routing: notification.routing,
            readBy: [...notification.readBy, _currentUserId!],
            sentViaFcm: notification.sentViaFcm,
            createdAt: notification.createdAt,
            expiresAt: notification.expiresAt,
            priority: notification.priority,
            isRead: true,
            sentViaSms: notification.sentViaSms,
            sentViaEmail: notification.sentViaEmail,
            scheduledFor: notification.scheduledFor,
            isScheduled: notification.isScheduled,
            updatedAt: notification.updatedAt,
          );
        }
        return notification;
      }).toList();

      _updateUnreadCount();
      notifyListeners();
      print('✅ تم تحديد جميع الإشعارات كمقروءة');
    } catch (e) {
      _error = 'فشل في تحديد جميع الإشعارات كمقروءة: ${e.toString()}';
      notifyListeners();
    }
  }

  // حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _notificationService.deleteNotification(notificationId);

      // تحديث القائمة المحلية
      _notifications.removeWhere((n) => n.id == notificationId);
      if (_selectedNotification?.id == notificationId) {
        _selectedNotification = null;
      }
      _updateUnreadCount();
      notifyListeners();
      print('🗑️ تم حذف الإشعار: $notificationId');
    } catch (e) {
      _error = 'فشل في حذف الإشعار: ${e.toString()}';
      notifyListeners();
    }
  }

  // تحديث عدد الإشعارات غير المقروءة
  void _updateUnreadCount() {
    if (!_hasValidUserId) {
      _unreadCount = 0;
      _unreadNotifications = [];
      return;
    }

    _unreadNotifications = _notifications.where((notification) {
      return !notification.readBy.any((id) => id.toString() == _currentUserId);
    }).toList();

    _unreadCount = _unreadNotifications.length;
    print('📊 تحديث العداد: $_unreadCount غير مقروء');
  }

  // دالة مساعدة للتحقق من قراءة إشعار
  bool isNotificationRead(AppNotification notification) {
    if (!_hasValidUserId) return false;
    return notification.readBy.any((id) => id.toString() == _currentUserId);
  }

  // إضافة إشعار جديد (للاستخدام مع FCM)
  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    _updateUnreadCount();
    notifyListeners();
    print('➕ تمت إضافة إشعار جديد: ${notification.title}');
  }

  // إضافة إشعارات متعددة
  void addNotifications(List<AppNotification> notifications) {
    _notifications.insertAll(0, notifications);
    _updateUnreadCount();
    notifyListeners();
  }

  // تحديد إشعار محدد
  void setSelectedNotification(AppNotification notification) {
    _selectedNotification = notification;
    notifyListeners();
  }

  // تحديث إشعار محدد
  void updateNotification(
      String notificationId, AppNotification updatedNotification) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = updatedNotification;
      _updateUnreadCount();
      notifyListeners();
    }
  }

  // مسح الخطأ
  void clearError() {
    _error = '';
    notifyListeners();
  }

  // مسح جميع الإشعارات
  void clearNotifications() {
    _notifications = [];
    _unreadNotifications = [];
    _unreadCount = 0;
    notifyListeners();
  }

  // معالجة نقر الإشعار
  Future<void> _handleNotificationTap(RemoteMessage message) async {
    try {
      final data = message.data;
      final screen = data['screen'];
      final params = data['params'];

      print('👆 نقر على إشعار: $screen');

      if (screen != null && screen.isNotEmpty) {
        // هنا يمكنك إضافة منطق التنقل بناءً على screen
        // مثال: Navigator.pushNamed(context, screen, arguments: params);
      }
    } catch (e) {
      print('❌ خطأ في معالجة نقر الإشعار: $e');
    }
  }

  // تحديث الإشعارات تلقائياً
  Future<void> refreshNotifications() async {
    await loadNotifications();
    await loadNotificationStats();
    print('🔄 تم تحديث الإشعارات');
  }

  // إعادة تعيين البيانات (للتسجيل الخروج)
  void reset() {
    _notifications = [];
    _unreadNotifications = [];
    _selectedNotification = null;
    _isLoading = false;
    _error = '';
    _unreadCount = 0;
    _currentUserId = null;
    _currentUser = null;
    _isMuted = false;
    notifyListeners();
    print('🔄 إعادة تعيين بيانات الإشعارات');
  }

  // تحميل البيانات عند تسجيل الدخول
  Future<void> initializeForUser(String userId, UserModel? user) async {
    _currentUserId = userId;
    _currentUser = user;
    await loadNotifications();
    await loadNotificationStats();
    print('👤 تهيئة الإشعارات للمستخدم: $userId');
  }

  // دالة لإختبار وصول الإشعارات
  Future<void> testNotification() async {
    try {
      if (!_isMuted) {
        await _playNotificationSound();
      }

      // إنشاء إشعار تجريبي
      final testNotification = AppNotification(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        title: 'إختبار الإشعارات 🔔',
        body: 'هذا إشعار تجريبي للتحقق من عمل النظام',
        type: 'system',
        data: NotificationData(),
        routing: NotificationRouting(),
        readBy: [],
        sentViaFcm: false,
        createdAt: DateTime.now(),
        expiresAt: DateTime.now().add(Duration(days: 30)),
        priority: 'normal',
        isRead: false,
        sentViaSms: false,
        sentViaEmail: false,
        scheduledFor: null,
        isScheduled: false,
        updatedAt: DateTime.now(),
      );

      addNotification(testNotification);
      print('✅ تم إرسال إشعار تجريبي');
    } catch (e) {
      print('❌ خطأ في الإختبار: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        print('📱 التطبيق في الواجهة الأمامية');
        // تحديث الإشعارات عند العودة للتطبيق
        refreshNotifications();
        break;
      case AppLifecycleState.inactive:
        print('⏸️ التطبيق غير نشط');
        break;
      case AppLifecycleState.paused:
        print('🔙 التطبيق في الخلفية');
        break;
      case AppLifecycleState.detached:
        print('❌ التطبيق مغلق');
        break;
      // case AppLifecycleState.hidden:
      //   // TODO: Handle this case.
      //   throw UnimplementedError();
      case AppLifecycleState.hidden:
        break; // ✅ Web safe
    }
  }
}
