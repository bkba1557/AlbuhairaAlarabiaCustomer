// // core/services/notification_service.dart
// import 'package:customer/data/models/notification_model.dart';
// import 'package:customer/data/repositories/notification_repository.dart';

// class NotificationService {
//   final NotificationRepository _repository = NotificationRepository();

//   // جلب إشعارات المستخدم
//   Future<List<AppNotification >> getUserNotifications({
//     int page = 1,
//     int limit = 20,
//     String? type,
//     bool? read,
//   }) async {
//     return await _repository.getUserNotifications(
//       page: page,
//       limit: limit,
//       type: type,
//       read: read,
//     );
//   }

//   // جلب إحصائيات الإشعارات
//   Future<Map<String, dynamic>> getNotificationStats() async {
//     return await _repository.getNotificationStats();
//   }

//   // تحديد إشعار كمقروء
//   Future<void> markAsRead(String notificationId) async {
//     await _repository.markAsRead(notificationId);
//   }

//   // تحديد جميع الإشعارات كمقروءة
//   Future<void> markAllAsRead() async {
//     await _repository.markAllAsRead();
//   }

//   // حذف إشعار
//   Future<void> deleteNotification(String notificationId) async {
//     await _repository.deleteNotification(notificationId);
//   }

// }

import 'package:customer/data/models/notification_model.dart';
import 'package:customer/data/repositories/notification_repository.dart';
import 'package:customer/data/datasources/local_datasource.dart';

class NotificationService {
  final NotificationRepository _repository = NotificationRepository();
  final LocalDataSource _localDataSource = LocalDataSource();

  Future<List<AppNotification>> getUserNotifications({
    int page = 1,
    int limit = 20,
    String? type,
    bool? read,
  }) async {
    return await _repository.getUserNotifications(
      page: page,
      limit: limit,
      type: type,
      read: read,
    );
  }

  Future<Map<String, dynamic>> getNotificationStats() async {
    return await _repository.getNotificationStats();
  }

  Future<void> markAsRead(String notificationId) async {
    await _repository.markAsRead(notificationId);
  }

  Future<void> markAllAsRead() async {
    await _repository.markAllAsRead();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _repository.deleteNotification(notificationId);
  }

  /// ✅ حفظ إشعار محليًا
  Future<void> saveNotificationLocally(AppNotification notification) async {
    await _localDataSource.init();

    final notifications = await _localDataSource.getList('notifications') ?? [];
    notifications.insert(0, notification.toJson());

    if (notifications.length > 100) {
      notifications.removeRange(100, notifications.length);
    }

    await _localDataSource.setList('notifications', notifications);
  }
}
