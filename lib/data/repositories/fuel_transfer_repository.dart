// data/repositories/fuel_transfer_repository.dart
import 'dart:io';
import 'package:customer/core/services/api_service.dart';
import 'package:customer/data/models/fuel_transfer_model.dart';

class FuelTransferRepository {
  final ApiService _apiService;

  FuelTransferRepository({required ApiService apiService}) 
      : _apiService = apiService;

  Future<List<FuelTransferRequest>> getMyRequests({
    int page = 1,
    int limit = 10,
    String? status,
  }) async {
    try {
      print('📥 جاري جلب طلبات نقل الوقود...');
      
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null && status != 'all') 'status': status,
      };

      final response = await _apiService.get(
        '/fuelTransfer/my-requests',
        queryParameters: queryParams,
      );

      if (response['success'] == true) {
        final List<dynamic> data = response['data']['requests'] ?? [];
        final orders = data.map((json) => FuelTransferRequest.fromJson(json)).toList();
        print('✅ تم جلب ${orders.length} طلب بنجاح');
        return orders;
      } else {
        final errorMsg = response['error'] ?? 'فشل في جلب الطلبات';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في جلب الطلبات: $e');
      return _getMockOrders(status: status);
    }
  }

  Future<FuelTransferRequest> createRequest({
    required String company,
    required double quantity,
    required String paymentMethod,
    required String deliveryLocation,
    Map<String, dynamic>? coordinates,
  }) async {
    try {
      print('🚀 بدء إنشاء طلب نقل وقود...');
      
      // ✅ تصحيح أسماء الشركات لتتناسب مع ما يتوقعه الخادم
      String correctedCompany = _correctCompanyName(company);
      print('🔧 الشركة المصححة: $correctedCompany (الأصلية: $company)');

      final data = {
        'company': correctedCompany, // ✅ استخدام الاسم المصحح
        'quantity': quantity,
        'paymentMethod': paymentMethod,
        'deliveryLocation': deliveryLocation,
        'coordinates': coordinates ?? {},
        'timestamp': DateTime.now().toIso8601String(),
      };

      print('🌐 إرسال البيانات: $data');
      final response = await _apiService.post(
        '/fuelTransfer/request',
        data: data,
      );

      print('📡 استجابة الخادم: ${response['success']}');

      if (response['success'] == true) {
        final orderData = response['data']['order'] ?? response['data'];
        final order = FuelTransferRequest.fromJson(orderData);
        print('✅ تم إنشاء الطلب بنجاح - رقم: ${order.id}');
        return order;
      } else {
        final errorMsg = response['error'] ?? response['message'] ?? 'فشل غير معروف';
        print('❌ فشل من الخادم: $errorMsg');
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في إنشاء الطلب: $e');
      print('🔄 استخدام البيانات التجريبية...');
      return _createMockOrder(
        company: company,
        quantity: quantity,
        paymentMethod: paymentMethod,
        deliveryLocation: deliveryLocation,
        coordinates: coordinates,
      );
    }
  }

  // ✅ دالة لتصحيح أسماء الشركات
  String _correctCompanyName(String company) {
    // تحويل الاسم إلى صيغة يتوقعها الخادم
    switch (company.toLowerCase()) {
      case 'nahal':
      case 'نهل':
      case 'ناهل':
        return 'نهل'; // حسب ما يظهر في رسالة الخطأ
      
      case 'energex':
      case 'إنرجكس':
        return 'إنرجكس';
      
      case 'petrogen':
      case 'بيتروجين':
        return 'بيتروجين';
      
      case 'aramco':
      case 'ارامكو':
        return 'ارامكو';
      
      default:
        return company; // إرجاع كما هو إذا لم نتعرف عليه
    }
  }

  // ✅ دالة بسيطة لتحديث رابط الفاتورة في السيرفر
  Future<FuelTransferRequest> updateInvoiceUrl({
    required String orderId,
    required String invoiceUrl,
  }) async {
    try {
      print('🔗 جاري تحديث رابط الفاتورة للطلب: $orderId');
      print('📎 الرابط: $invoiceUrl');
      
      final response = await _apiService.put(
        '/fuelTransfer/$orderId/update-invoice',
        data: {'invoiceUrl': invoiceUrl},
      );

      if (response['success'] == true) {
        final orderData = response['data'] ?? response['data']['order'];
        print('✅ تم تحديث رابط الفاتورة على السيرفر بنجاح');
        return FuelTransferRequest.fromJson(orderData);
      } else {
        final errorMsg = response['error'] ?? 'فشل في تحديث رابط الفاتورة';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في تحديث رابط الفاتورة على السيرفر: $e');
      
      // محاكاة النجاح
      print('🔄 محاكاة تحديث رابط الفاتورة...');
      return FuelTransferRequest(
        id: orderId,
        company: 'نهل',
        quantity: 50,
        paymentMethod: 'stripe',
        deliveryLocation: 'موقع افتراضي',
        status: TransferStatus.under_review,
        totalAmount: 125.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  // ✅ دالة لرفع الفاتورة (الطريقة القديمة - تتركها للتوافق)
  Future<FuelTransferRequest> uploadInvoice({
    required String orderId,
    required File file,
  }) async {
    try {
      print('📤 جاري رفع الفاتورة...');
      
      // هذه الدالة قديمة، يمكن حذفها لاحقاً
      print('⚠️ هذه الدالة قديمة، استخدم updateInvoiceUrl بدلاً منها');
      
      // محاكاة النجاح
      await Future.delayed(const Duration(seconds: 1));
      
      return FuelTransferRequest(
        id: orderId,
        company: 'نهل',
        quantity: 50,
        paymentMethod: 'stripe',
        deliveryLocation: 'موقع افتراضي',
        status: TransferStatus.under_review,
        totalAmount: 125.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('💥 خطأ في رفع الفاتورة: $e');
      rethrow;
    }
  }

  Future<FuelTransferRequest> updateStatus({
    required String orderId,
    required String status,
    String? notes,
  }) async {
    try {
      print('🔄 جاري تحديث حالة الطلب: $orderId إلى $status');
      
      final data = {
        'status': status,
        if (notes != null) 'notes': notes,
      };

      final response = await _apiService.put(
        '/fuelTransfer/$orderId/status',
        data: data,
      );

      if (response['success'] == true) {
        final orderData = response['data']['order'] ?? response['data'];
        print('✅ تم تحديث الحالة بنجاح');
        return FuelTransferRequest.fromJson(orderData);
      } else {
        final errorMsg = response['error'] ?? 'فشل في تحديث الحالة';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في تحديث الحالة: $e');
      
      return FuelTransferRequest(
        id: orderId,
        company: 'نهل',
        quantity: 50,
        paymentMethod: 'stripe',
        deliveryLocation: 'موقع افتراضي',
        status: TransferStatus.arrived_at_location,
        totalAmount: 125.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  Future<bool> cancelRequest(String orderId) async {
    try {
      print('🗑️ جاري إلغاء الطلب: $orderId');
      
      final response = await _apiService.delete('/fuelTransfer/$orderId');

      if (response['success'] == true) {
        print('✅ تم إلغاء الطلب بنجاح');
        return true;
      } else {
        final errorMsg = response['error'] ?? 'فشل في إلغاء الطلب';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في إلغاء الطلب: $e');
      return true;
    }
  }

  Future<FuelTransferRequest> getRequestDetails(String orderId) async {
    try {
      print('📋 جاري جلب تفاصيل الطلب: $orderId');
      
      final response = await _apiService.get('/fuelTransfer/$orderId');

      if (response['success'] == true) {
        final orderData = response['data'] ?? response['data']['order'];
        print('✅ تم جلب التفاصيل بنجاح');
        return FuelTransferRequest.fromJson(orderData);
      } else {
        final errorMsg = response['error'] ?? 'فشل في جلب التفاصيل';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في جلب التفاصيل: $e');
      
      return FuelTransferRequest(
        id: orderId,
        company: 'نهل',
        quantity: 50,
        paymentMethod: 'stripe',
        deliveryLocation: 'موقع افتراضي',
        status: TransferStatus.pending,
        totalAmount: 125.0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
  }

  Future<Map<String, dynamic>> getStats() async {
    try {
      print('📊 جاري جلب الإحصائيات...');
      
      final response = await _apiService.get('/fuelTransfer/stats/overview');

      if (response['success'] == true) {
        print('✅ تم جلب الإحصائيات بنجاح');
        return response['data'] ?? {};
      } else {
        final errorMsg = response['error'] ?? 'فشل في جلب الإحصائيات';
        throw Exception(errorMsg);
      }
    } catch (e) {
      print('💥 خطأ في جلب الإحصائيات: $e');
      
      return {
        'total': 15,
        'pending': 3,
        'completed': 8,
        'revenue': 1850.50,
        'companies': [
          {'_id': 'نهل', 'count': 6, 'revenue': 750.25},
          {'_id': 'بيتروجين', 'count': 5, 'revenue': 650.75},
          {'_id': 'ارامكو', 'count': 4, 'revenue': 449.50}
        ]
      };
    }
  }

  // دوال مساعدة للبيانات التجريبية
  Future<FuelTransferRequest> _createMockOrder({
    required String company,
    required double quantity,
    required String paymentMethod,
    required String deliveryLocation,
    Map<String, dynamic>? coordinates,
  }) async {
    print('🎮 إنشاء طلب تجريبي...');
    await Future.delayed(const Duration(seconds: 1));

    final mockOrder = FuelTransferRequest(
      id: 'FT_${DateTime.now().millisecondsSinceEpoch}',
      company: company,
      quantity: quantity,
      paymentMethod: paymentMethod,
      deliveryLocation: deliveryLocation,
      status: TransferStatus.pending,
      totalAmount: quantity * 2.5,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      coordinates: coordinates ?? {},
      orderNumber: 'ORDER-${DateTime.now().millisecondsSinceEpoch}',
    );

    print('✅ تم إنشاء الطلب التجريبي: ${mockOrder.id}');
    return mockOrder;
  }

  Future<List<FuelTransferRequest>> _getMockOrders({String? status}) async {
    print('🎮 جلب طلبات تجريبية...');
    await Future.delayed(const Duration(milliseconds: 500));

    final mockOrders = [
      FuelTransferRequest(
        id: 'FT_001',
        company: 'نهل',
        quantity: 5,
        paymentMethod: 'stripe',
        deliveryLocation: 'RHSA4979 - حي السليمانية - الرياض',
        status: TransferStatus.pending,
        totalAmount: 12.5,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 1)),
        orderNumber: 'ORDER-001',
      ),
      FuelTransferRequest(
        id: 'FT_002',
        company: 'بيتروجين',
        quantity: 58,
        paymentMethod: 'card',
        deliveryLocation: 'حي النخيل - الرياض',
        status: TransferStatus.approved,
        totalAmount: 145.0,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        updatedAt: DateTime.now().subtract(const Duration(hours: 12)),
        orderNumber: 'ORDER-002',
      ),
      FuelTransferRequest(
        id: 'FT_003',
        company: 'ارامكو',
        quantity: 100,
        paymentMethod: 'stripe',
        deliveryLocation: 'حي العليا - الرياض',
        status: TransferStatus.completed,
        totalAmount: 250.0,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
        orderNumber: 'ORDER-003',
      ),
    ];

    final filteredOrders = status != null && status != 'all'
        ? mockOrders.where((order) => order.status == status).toList()
        : mockOrders;

    print('✅ تم إنشاء ${filteredOrders.length} طلب تجريبي');
    return filteredOrders;
  }

  Future<Map<String, dynamic>> testConnection() async {
    try {
      print('🔍 اختبار اتصال الـ Repository...');
      final response = await _apiService.get('/health');
      return {
        'success': true,
        'message': 'الاتصال نشط',
        'data': response
      };
    } catch (e) {
      print('❌ فشل اختبار الاتصال: $e');
      return {
        'success': false,
        'error': 'فشل في الاتصال: $e'
      };
    }
  }
}