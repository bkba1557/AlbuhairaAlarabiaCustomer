// data/repositories/notification_repository.dart - التصحيح الكامل
import 'dart:convert';
import 'package:customer/core/constants/app_constants.dart';
import 'package:http/http.dart' as http;
import 'package:customer/data/models/notification_model.dart';
import 'package:customer/core/services/storage_service.dart';
import 'package:customer/core/services/auth_service.dart';

class NotificationRepository {
  final StorageService _storageService = StorageService();
  final AuthService _authService = AuthService();
  final String _baseUrl = '${AppConstants.baseUrl}/notifications';

  Future<String> _getToken() async {
    return await _storageService.getString(AppConstants.tokenKey) ?? '';
  }

  // الحصول على userId للمستخدم الحالي - **التصحيح هنا**
  Future<String?> _getCurrentUserId() async {
    try {
      // الطريقة 1: استخدام دالة getCurrentUser من AuthService
      final userData = await _authService.getCurrentUser();
      
      if (userData != null) {
        // التحقق من أن userData هي Map
        if (userData is Map<String, dynamic>) {
          final userId = userData['id']?.toString() ?? userData['_id']?.toString();
          if (userId != null && userId.isNotEmpty) {
            print('✅ تم الحصول على userId من getCurrentUser: $userId');
            return userId;
          }
        }
      }
      
      // الطريقة 2: استخدام خاصية userId مباشرة من AuthService
      final userIdFromAuth = _authService.userId;
      if (userIdFromAuth != null && userIdFromAuth.isNotEmpty) {
        print('✅ تم الحصول على userId من AuthService.userId: $userIdFromAuth');
        return userIdFromAuth;
      }
      
      // الطريقة 3: استخدام دالة getCurrentUserId إذا كانت موجودة
      try {
        // تحقق من وجود الدالة أولاً
        if (_authService.getCurrentUserId != null) {
          final userId = await _authService.getCurrentUserId();
          if (userId != null && userId.isNotEmpty) {
            print('✅ تم الحصول على userId من getCurrentUserId: $userId');
            return userId;
          }
        }
      } catch (e) {
        print('⚠️ خطأ في getCurrentUserId: $e');
      }
      
      // الطريقة 4: فك تشفير التوكن
      final token = await _getToken();
      if (token.isNotEmpty) {
        final userIdFromToken = await _getUserIdFromToken(token);
        if (userIdFromToken != null) {
          print('✅ تم الحصول على userId من التوكن: $userIdFromToken');
          return userIdFromToken;
        }
      }
      
      print('⚠️ تحذير: لم يتم العثور على userId');
      return null;
    } catch (e) {
      print('❌ خطأ في الحصول على userId: $e');
      return null;
    }
  }

  Future<void> debugRawNotifications() async {
  try {
    final token = await _getToken();
    
    if (token.isEmpty) {
      print('❌ لا يوجد token');
      return;
    }

    final uri = Uri.parse('$_baseUrl/my-notifications?page=1&limit=5');
    print('🔍 اختبار الرابط: $uri');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('📡 حالة الاستجابة: ${response.statusCode}');
    print('📄 النص الكامل للاستجابة: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('✅ نجاح الاستجابة: ${data['success']}');
      
      if (data['data'] != null && data['data'] is List) {
        final List<dynamic> notifications = data['data'];
        print('📊 عدد الإشعارات: ${notifications.length}');
        
        for (var i = 0; i < notifications.length; i++) {
          print('\n=== إشعار $i ===');
          print('البيانات: ${notifications[i]}');
          print('النوع: ${notifications[i].runtimeType}');
          
          if (notifications[i] is Map) {
            final Map<String, dynamic> notification = notifications[i];
            print('المفاتيح: ${notification.keys.toList()}');
            print('readBy: ${notification['readBy']}');
            print('نوع readBy: ${notification['readBy']?.runtimeType}');
          }
        }
      }
    }
  } catch (e) {
    print('❌ خطأ في الاختبار: $e');
  }
}

Future<List<AppNotification>> getUserNotifications({
  int page = 1,
  int limit = 20,
  String? type,
  bool? read,
}) async {
  try {
    final token = await _getToken();
    
    if (token.isEmpty) {
      throw Exception('لم يتم العثور على رمز المصادقة، يرجى تسجيل الدخول مرة أخرى');
    }

    final uri = Uri.parse('$_baseUrl/my-notifications')
        .replace(queryParameters: {
          'page': page.toString(),
          'limit': limit.toString(),
          if (type != null) 'type': type,
          if (read != null) 'read': read.toString(),
        });

    print('🌐 جلب إشعارات المستخدم من: $uri');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('📡 استجابة السيرفر: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        final List<dynamic> notificationsJson = data['data'] ?? [];
        print('✅ تم جلب ${notificationsJson.length} إشعار بنجاح');
        
        // **الخطوة المهمة: تحويل البيانات بشكل آمن**
        final List<AppNotification> notifications = [];
        
        for (var i = 0; i < notificationsJson.length; i++) {
          try {
            final jsonItem = notificationsJson[i];
            print('📄 معالجة إشعار $i: $jsonItem');
            
            final notification = AppNotification.fromJson(jsonItem);
            notifications.add(notification);
          } catch (e) {
            print('⚠️ خطأ في تحويل إشعار $i: $e');
            print('⚠️ بيانات الإشعار المعطوبة: ${notificationsJson[i]}');
            // تخطي هذا الإشعار واستمر
            continue;
          }
        }
        
        // تحديث حالة القراءة بعد تحويل جميع الإشعارات
        await _updateNotificationsReadStatus(notifications);
        
        return notifications;
      } else {
        throw Exception(data['message'] ?? 'فشل في جلب الإشعارات');
      }
    } else if (response.statusCode == 401) {
      throw Exception('انتهت جلسة العمل، يرجى تسجيل الدخول مرة أخرى');
    } else {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'فشل في جلب الإشعارات: ${response.statusCode}');
    }
  } catch (e) {
    print('❌ خطأ في جلب الإشعارات: $e');
    print('❌ نوع الخطأ: ${e.runtimeType}');
    rethrow;
  }
}


Future<void> _updateNotificationsReadStatus(List<AppNotification> notifications) async {
  try {
    final currentUserId = await _getCurrentUserId();
    if (currentUserId == null) return;
    
    for (var i = 0; i < notifications.length; i++) {
      try {
        final notification = notifications[i];
        bool isRead = false;
        
        // التحقق بشكل آمن من readBy
        if (notification.readBy.isNotEmpty) {
          for (var j = 0; j < notification.readBy.length; j++) {
            final readByItem = notification.readBy[j];
            if (readByItem != null && readByItem.toString() == currentUserId) {
              isRead = true;
              break;
            }
          }
        }
        
        // تحديث الإشعار
        notifications[i] = AppNotification(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          userId: notification.userId,
          broadcast: notification.broadcast,
          targetGroup: notification.targetGroup,
          type: notification.type,
          data: notification.data,
          routing: notification.routing,
          readBy: notification.readBy,
          sentViaFcm: notification.sentViaFcm,
          createdAt: notification.createdAt,
          expiresAt: notification.expiresAt,
          priority: notification.priority,
          isRead: isRead,
          sentViaSms: notification.sentViaSms,
          sentViaEmail: notification.sentViaEmail,
          scheduledFor: notification.scheduledFor,
          isScheduled: notification.isScheduled,
          updatedAt: notification.updatedAt,
        );
      } catch (e) {
        print('⚠️ خطأ في تحديث إشعار $i: $e');
      }
    }
  } catch (e) {
    print('⚠️ خطأ في تحديث حالة القراءة: $e');
  }
}
  // جلب إحصائيات الإشعارات للمستخدم الحالي
  Future<Map<String, dynamic>> getNotificationStats() async {
    try {
      final token = await _getToken();
      
      if (token.isEmpty) {
        throw Exception('لم يتم العثور على رمز المصادقة، يرجى تسجيل الدخول مرة أخرى');
      }

      final uri = Uri.parse('$_baseUrl/stats');
      print('🌐 جلب إحصائيات الإشعارات من: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 استجابة السيرفر: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print('✅ تم جلب الإحصائيات بنجاح');
          return data['data'] ?? {};
        } else {
          throw Exception(data['message'] ?? 'فشل في جلب الإحصائيات');
        }
      } else if (response.statusCode == 401) {
        throw Exception('انتهت جلسة العمل، يرجى تسجيل الدخول مرة أخرى');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'فشل في جلب الإحصائيات: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ خطأ في جلب الإحصائيات: $e');
      rethrow;
    }
  }

  // تحديد إشعار كمقروء
  Future<void> markAsRead(String notificationId) async {
    try {
      final token = await _getToken();
      
      if (token.isEmpty) {
        throw Exception('لم يتم العثور على رمز المصادقة، يرجى تسجيل الدخول مرة أخرى');
      }

      // الرابط الصحيح لتحديد الإشعار كمقروء
      final uri = Uri.parse('$_baseUrl/$notificationId/read');
      print('📖 تحديث حالة الإشعار كمقروء: $uri');

      final response = await http.patch(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 استجابة السيرفر: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print('✅ تم تحديث حالة الإشعار كمقروء بنجاح');
        } else {
          throw Exception(data['message'] ?? 'فشل في تحديث حالة الإشعار');
        }
      } else if (response.statusCode == 401) {
        throw Exception('انتهت جلسة العمل، يرجى تسجيل الدخول مرة أخرى');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'فشل في تحديث حالة الإشعار: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ خطأ في تحديد الإشعار كمقروء: $e');
      rethrow;
    }
  }

  // تحديد جميع الإشعارات كمقروءة
  Future<void> markAllAsRead() async {
    try {
      final token = await _getToken();
      
      if (token.isEmpty) {
        throw Exception('لم يتم العثور على رمز المصادقة، يرجى تسجيل الدخول مرة أخرى');
      }

      final uri = Uri.parse('$_baseUrl/mark-all-read');
      print('📖 تحديث جميع الإشعارات كمقروءة: $uri');

      final response = await http.patch(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 استجابة السيرفر: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print('✅ تم تحديث جميع الإشعارات كمقروءة بنجاح');
        } else {
          throw Exception(data['message'] ?? 'فشل في تحديث الإشعارات');
        }
      } else if (response.statusCode == 401) {
        throw Exception('انتهت جلسة العمل، يرجى تسجيل الدخول مرة أخرى');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'فشل في تحديث الإشعارات: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ خطأ في تحديد جميع الإشعارات كمقروءة: $e');
      rethrow;
    }
  }

  // حذف إشعار
  Future<void> deleteNotification(String notificationId) async {
    try {
      final token = await _getToken();
      
      if (token.isEmpty) {
        throw Exception('لم يتم العثور على رمز المصادقة، يرجى تسجيل الدخول مرة أخرى');
      }

      final uri = Uri.parse('$_baseUrl/$notificationId');
      print('🗑️ حذف الإشعار: $uri');

      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('📡 استجابة السيرفر: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          print('✅ تم حذف الإشعار بنجاح');
        } else {
          throw Exception(data['message'] ?? 'فشل في حذف الإشعار');
        }
      } else if (response.statusCode == 401) {
        throw Exception('انتهت جلسة العمل، يرجى تسجيل الدخول مرة أخرى');
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'فشل في حذف الإشعار: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ خطأ في حذف الإشعار: $e');
      rethrow;
    }
  }

  // دالة مساعدة لفك تشفير التوكن والحصول على userId
  Future<String?> _getUserIdFromToken(String token) async {
    try {
      if (token.isEmpty) return null;
      
      // طريقة لفك التوكن JWT
      final parts = token.split('.');
      if (parts.length != 3) {
        return null;
      }
      
      final payload = parts[1];
      
      // إضافة padding إذا لزم الأمر
      String normalizedPayload;
      switch (payload.length % 4) {
        case 1:
          normalizedPayload = payload + '===';
          break;
        case 2:
          normalizedPayload = payload + '==';
          break;
        case 3:
          normalizedPayload = payload + '=';
          break;
        default:
          normalizedPayload = payload;
      }
      
      try {
        final decodedPayload = utf8.decode(base64Url.decode(normalizedPayload));
        final payloadJson = json.decode(decodedPayload);
        
        // محاولة الحصول على userId من أماكن مختلفة
        return payloadJson['userId']?.toString() ?? 
               payloadJson['sub']?.toString() ??
               payloadJson['id']?.toString() ??
               payloadJson['_id']?.toString();
      } catch (e) {
        print('❌ خطأ في فك تشفير التوكن: $e');
        return null;
      }
    } catch (e) {
      print('❌ خطأ في معالجة التوكن: $e');
      return null;
    }
  }

  // دالة لفحص اتصال الباك إند
  Future<void> testConnection() async {
    try {
      final token = await _getToken();
      print('=== 🔍 فحص اتصال الباك إند ===');
      print('🔑 حالة التوكن: ${token.isNotEmpty ? "موجود" : "مفقود"}');
      print('🌐 الرابط الأساسي: $_baseUrl');
      
      if (token.isEmpty) {
        print('❌ خطأ: التوكن مفقود');
        throw Exception('التوكن مفقود، يرجى تسجيل الدخول');
      }

      // فك تشفير التوكن للحصول على userId
      final userId = await _getUserIdFromToken(token);
      print('👤 userId من التوكن: $userId');

      // اختبار جلب الإشعارات
      print('📋 اختبار جلب الإشعارات...');
      try {
        final notifications = await getUserNotifications(page: 1, limit: 5);
        print('✅ تم جلب ${notifications.length} إشعار بنجاح');
        print('📊 عينة من الإشعارات:');
        for (var notification in notifications.take(2)) {
          print('  - ${notification.title} (${notification.type}) - مقروء: ${notification.isRead}');
        }
      } catch (e) {
        print('⚠️ تحذير: فشل جلب الإشعارات: $e');
      }

      // اختبار جلب الإحصائيات
      print('📊 اختبار جلب الإحصائيات...');
      try {
        final stats = await getNotificationStats();
        print('✅ الإحصائيات: $stats');
      } catch (e) {
        print('⚠️ تحذير: فشل جلب الإحصائيات: $e');
      }

      print('✅ فحص الاتصال مع الباك إند مكتمل');
    } catch (e) {
      print('❌ فحص الاتصال فشل: $e');
      rethrow;
    }
  }
}