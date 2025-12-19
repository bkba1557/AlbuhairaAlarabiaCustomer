// data/models/notification_model.dart - النسخة الكاملة المصححة
import 'dart:convert';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String? userId;
  final bool broadcast;
  final String? targetGroup;
  final String type;
  final NotificationData data;
  final NotificationRouting routing;
  final List<dynamic> readBy;
  final bool sentViaFcm;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final String priority;
  final bool isRead;
  final bool? sentViaSms;
  final bool? sentViaEmail;
  final DateTime? scheduledFor;
  final bool? isScheduled;
  final DateTime? updatedAt;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    this.userId,
    this.broadcast = false,
    this.targetGroup,
    required this.type,
    required this.data,
    required this.routing,
    required this.readBy,
    required this.sentViaFcm,
    required this.createdAt,
    this.expiresAt,
    required this.priority,
    required this.isRead,
    this.sentViaSms,
    this.sentViaEmail,
    this.scheduledFor,
    this.isScheduled,
    this.updatedAt,
  });

factory AppNotification.fromJson(dynamic jsonData) {
  try {
    print('🔍 بدء تحويل JSON: $jsonData');
    print('🔍 نوع البيانات: ${jsonData.runtimeType}');
    
    // تحويل إلى Map إذا لزم الأمر
    Map<String, dynamic> json;
    if (jsonData is Map<String, dynamic>) {
      json = jsonData;
    } else if (jsonData is Map) {
      json = Map<String, dynamic>.from(jsonData);
    } else {
      print('❌ خطأ: بيانات الإشعار ليست Map');
      throw Exception('بيانات غير صالحة للإشعار: $jsonData');
    }
    
    // 🔥 **أهم جزء: معالجة readBy بطرق مختلفة**
    List<dynamic> readByList = _parseReadBySafely(json['readBy']);
    
    print('✅ readBy النهائي: $readByList');
    
    // معالجة تاريخ الإنشاء
    DateTime createdAt;
    try {
      createdAt = DateTime.parse(json['createdAt']?.toString() ?? DateTime.now().toIso8601String());
    } catch (e) {
      print('⚠️ خطأ في تحويل createdAt: $e');
      createdAt = DateTime.now();
    }
    
    // معالجة تاريخ الانتهاء
    DateTime? expiresAt;
    try {
      if (json['expiresAt'] != null) {
        expiresAt = DateTime.parse(json['expiresAt'].toString());
      }
    } catch (e) {
      print('⚠️ خطأ في تحويل expiresAt: $e');
      expiresAt = null;
    }
    
    // معالجة البيانات
    final notificationData = json['data'] != null && json['data'] is Map
        ? NotificationData.fromJson(Map<String, dynamic>.from(json['data']))
        : NotificationData.fromJson({});
    
    // معالجة التوجيه
    final notificationRouting = json['routing'] != null && json['routing'] is Map
        ? NotificationRouting.fromJson(Map<String, dynamic>.from(json['routing']))
        : NotificationRouting.fromJson({});
    
    return AppNotification(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? 'temp_${DateTime.now().millisecondsSinceEpoch}',
      title: json['title']?.toString() ?? 'بدون عنوان',
      body: json['body']?.toString() ?? '',
      userId: json['user']?.toString(),
      broadcast: json['broadcast'] ?? false,
      targetGroup: json['targetGroup']?.toString(),
      type: json['type']?.toString() ?? 'system',
      data: notificationData,
      routing: notificationRouting,
      readBy: readByList,
      sentViaFcm: json['sentViaFcm'] ?? false,
      createdAt: createdAt,
      expiresAt: expiresAt,
      priority: json['priority']?.toString() ?? 'normal',
      isRead: false, // سيتم تحديثه لاحقاً
      sentViaSms: json['sentViaSms'] ?? false,
      sentViaEmail: json['sentViaEmail'] ?? false,
      scheduledFor: _parseDateTime(json['scheduledFor']),
      isScheduled: json['isScheduled'] ?? false,
      updatedAt: _parseDateTime(json['updatedAt']) ?? DateTime.now(),
    );
  } catch (e) {
    print('❌ خطأ كبير في fromJson: $e');
    print('❌ بيانات JSON المسببة للمشكلة: $jsonData');
    
    // إرجاع إشعار افتراضي لتجنب انهيار التطبيق
    return AppNotification(
      id: 'error_${DateTime.now().millisecondsSinceEpoch}',
      title: 'إشعار',
      body: 'تعذر تحميل محتوى الإشعار',
      type: 'system',
      data: NotificationData.fromJson({}),
      routing: NotificationRouting.fromJson({}),
      readBy: [],
      sentViaFcm: false,
      createdAt: DateTime.now(),
      expiresAt: null,
      priority: 'normal',
      isRead: false,
      sentViaSms: false,
      sentViaEmail: false,
      scheduledFor: null,
      isScheduled: false,
      updatedAt: DateTime.now(),
    );
  }
}

// دالة مساعدة لتحليل readBy بشكل آمن
static List<dynamic> _parseReadBySafely(dynamic readByData) {
  if (readByData == null) {
    return [];
  }
  
  print('📋 readBy الأصلي: $readByData');
  print('📋 نوع readBy: ${readByData.runtimeType}');
  
  try {
    if (readByData is List) {
      print('✅ readBy هو List بالفعل');
      return List<dynamic>.from(readByData);
    }
    
    if (readByData is String) {
      print('✅ readBy هو String');
      final str = readByData.trim();
      
      // إذا كان String فارغاً
      if (str.isEmpty) {
        return [];
      }
      
      // إذا كان String يبدأ بـ [ وينتهي بـ ]، حاول تحليله كـ JSON
      if (str.startsWith('[') && str.endsWith(']')) {
        try {
          print('🔍 محاولة تحليل JSON String: $str');
          final parsed = jsonDecode(str);
          if (parsed is List) {
            print('✅ تم تحليل JSON String بنجاح');
            return List<dynamic>.from(parsed);
          } else {
            print('⚠️ JSON المحلل ليس List');
            return [str];
          }
        } catch (e) {
          print('⚠️ فشل تحليل JSON String: $e');
          return [str];
        }
      } else {
        // إذا كان String عادي، عده كقيمة واحدة
        return [str];
      }
    }
    
    // إذا كان رقم أو أي نوع آخر
    print('✅ readBy هو نوع آخر: ${readByData.runtimeType}');
    return [readByData];
    
  } catch (e) {
    print('❌ خطأ في _parseReadBySafely: $e');
    return [];
  }
}

// دالة مساعدة لتحليل التاريخ
static DateTime? _parseDateTime(dynamic dateData) {
  if (dateData == null) {
    return null;
  }
  
  try {
    if (dateData is String) {
      return DateTime.parse(dateData);
    } else if (dateData is DateTime) {
      return dateData;
    } else if (dateData is int) {
      return DateTime.fromMillisecondsSinceEpoch(dateData);
    }
  } catch (e) {
    print('⚠️ خطأ في تحويل التاريخ: $e');
  }
  
  return null;
}

  // دالة مساعدة لتحليل readBy بدون استخدام json.decode
 

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'user': userId,
      'broadcast': broadcast,
      'targetGroup': targetGroup,
      'type': type,
      'data': data.toJson(),
      'routing': routing.toJson(),
      'readBy': readBy,
      'sentViaFcm': sentViaFcm,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'priority': priority,
      'isRead': isRead,
    };
  }

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    String? userId,
    bool? broadcast,
    String? targetGroup,
    String? type,
    NotificationData? data,
    NotificationRouting? routing,
    List<dynamic>? readBy,
    bool? sentViaFcm,
    DateTime? createdAt,
    DateTime? expiresAt,
    String? priority,
    bool? isRead,
    bool? sentViaSms,
    bool? sentViaEmail,
    DateTime? scheduledFor,
    bool? isScheduled,
    DateTime? updatedAt,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      userId: userId ?? this.userId,
      broadcast: broadcast ?? this.broadcast,
      targetGroup: targetGroup ?? this.targetGroup,
      type: type ?? this.type,
      data: data ?? this.data,
      routing: routing ?? this.routing,
      readBy: readBy ?? this.readBy,
      sentViaFcm: sentViaFcm ?? this.sentViaFcm,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      priority: priority ?? this.priority,
      isRead: isRead ?? this.isRead,
      sentViaSms: sentViaSms ?? this.sentViaSms,
      sentViaEmail: sentViaEmail ?? this.sentViaEmail,
      scheduledFor: scheduledFor ?? this.scheduledFor,
      isScheduled: isScheduled ?? this.isScheduled,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // دالة مساعدة لتنسيق التاريخ
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 1) {
      return 'الآن';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} دقيقة';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} يوم';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  // الحصول على أيقونة حسب النوع
  String get typeIcon {
    switch (type) {
      case 'order_new':
        return '🆕';
      case 'order_assigned_to_driver':
        return '🚗';
      case 'order_delivered':
        return '✅';
      case 'order_completed':
        return '🏁';
      case 'order_cancelled':
        return '❌';
      case 'payment_verified':
        return '💰';
      case 'payment_failed':
        return '💳';
      case 'chat_message':
        return '💬';
      case 'incoming_call':
        return '📞';
      case 'new_offer':
        return '🎁';
      case 'profile_approved':
        return '👤';
      case 'system':
        return '🔔';
      default:
        return '📢';
    }
  }

  // الحصول على لون حسب الأولوية
  int get priorityColor {
    switch (priority) {
      case 'urgent':
        return 0xFFFF0000; // أحمر
      case 'high':
        return 0xFFFFA500; // برتقالي
      case 'normal':
        return 0xFF2196F3; // أزرق
      case 'low':
        return 0xFF4CAF50; // أخضر
      default:
        return 0xFF9E9E9E; // رمادي
    }
  }
}

class NotificationData {
  final String? orderId;
  final String? orderNumber;
  final String? driverId;
  final String? customerId;
  final String? chatId;
  final String? callId;
  final double? amount;
  final Map<String, dynamic>? location;
  final String? code;
  final String? status;
  final Map<String, dynamic>? metadata;

  NotificationData({
    this.orderId,
    this.orderNumber,
    this.driverId,
    this.customerId,
    this.chatId,
    this.callId,
    this.amount,
    this.location,
    this.code,
    this.status,
    this.metadata,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    return NotificationData(
      orderId: json['orderId']?.toString(),
      orderNumber: json['orderNumber']?.toString(),
      driverId: json['driverId']?.toString(),
      customerId: json['customerId']?.toString(),
      chatId: json['chatId']?.toString(),
      callId: json['callId']?.toString(),
      amount: json['amount'] != null 
          ? (json['amount'] is num ? json['amount'].toDouble() : 0.0)
          : null,
      location: json['location'] != null 
          ? Map<String, dynamic>.from(json['location'])
          : null,
      code: json['code']?.toString(),
      status: json['status']?.toString(),
      metadata: json['metadata'] != null 
          ? Map<String, dynamic>.from(json['metadata'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNumber': orderNumber,
      'driverId': driverId,
      'customerId': customerId,
      'chatId': chatId,
      'callId': callId,
      'amount': amount,
      'location': location,
      'code': code,
      'status': status,
      'metadata': metadata,
    };
  }
}

class NotificationRouting {
  final String screen;
  final Map<String, dynamic> params;
  final String action;

  NotificationRouting({
    this.screen = '',
    this.params = const {},
    this.action = '',
  });

  factory NotificationRouting.fromJson(Map<String, dynamic> json) {
    return NotificationRouting(
      screen: json['screen'] ?? '',
      params: Map<String, dynamic>.from(json['params'] ?? {}),
      action: json['action'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'screen': screen,
      'params': params,
      'action': action,
    };
  }
}

// نموذج للإحصائيات
class NotificationStats {
  final int total;
  final int unread;
  final int today;
  final int read;

  NotificationStats({
    required this.total,
    required this.unread,
    required this.today,
    required this.read,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) {
    return NotificationStats(
      total: json['total'] ?? 0,
      unread: json['unread'] ?? 0,
      today: json['today'] ?? 0,
      read: json['read'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total': total,
      'unread': unread,
      'today': today,
      'read': read,
    };
  }
}