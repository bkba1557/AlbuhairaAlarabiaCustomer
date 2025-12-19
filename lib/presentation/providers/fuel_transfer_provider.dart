// providers/fuel_transfer_provider.dart
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:customer/core/services/api_service.dart';
import 'package:customer/data/models/fuel_transfer_model.dart';
import 'package:customer/data/repositories/fuel_transfer_repository.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart';

class FuelTransferProvider with ChangeNotifier {
  final FuelTransferRepository _repository;
  final ApiService _apiService;
  // ✅ نفس طريقة CompleteProfileRepository: استخدام FirebaseFirestore.instance مباشرة
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  FuelTransferProvider({
    required FuelTransferRepository repository,
    required ApiService apiService,
    // ❌ إزالة firestore من المعاملات لأنه غير ضروري
  }) : _repository = repository,
       _apiService = apiService {
    print('✅ FuelTransferProvider initialized with FirebaseFirestore');
  }

  List<FuelTransferRequest> _orders = [];
  bool _isLoading = false;
  String? _error;
  FuelTransferRequest? _currentRequest;

  List<FuelTransferRequest> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  FuelTransferRequest? get currentRequest => _currentRequest;

  // جلب طلبات المستخدم
  Future<void> fetchMyRequests({String? status}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('📥 جاري جلب طلبات نقل الوقود...');
      _orders = await _repository.getMyRequests(status: status);
      
      print('✅ تم جلب ${_orders.length} طلب بنجاح');
    } catch (e) {
      _error = 'فشل في جلب الطلبات: ${e.toString()}';
      print('❌ خطأ في جلب الطلبات: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إنشاء طلب جديد
  Future<bool> createRequest({
    required String company,
    required double quantity,
    required String paymentMethod,
    required String deliveryLocation,
    Map<String, dynamic>? coordinates,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🎯 بدء إنشاء طلب نقل وقود...');
      print('📦 البيانات المدخلة:');
      print('   - الشركة: $company');
      print('   - الكمية: $quantity');
      print('   - طريقة الدفع: $paymentMethod');
      print('   - موقع التسليم: $deliveryLocation');
      
      final newOrder = await _repository.createRequest(
        company: company,
        quantity: quantity,
        paymentMethod: paymentMethod,
        deliveryLocation: deliveryLocation,
        coordinates: coordinates,
      );

      // إضافة الطلب الجديد للقائمة
      _orders.insert(0, newOrder);
      _currentRequest = newOrder;
      
      print('✅ تم إنشاء الطلب بنجاح - رقم الطلب: ${newOrder.id}');
      return true;
    } catch (e) {
      _error = 'فشل في إنشاء الطلب: ${e.toString()}';
      print('❌ خطأ في إنشاء الطلب: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إنشاء طلب مع التحقق
  Future<bool> createRequestWithValidation({
    required String company,
    required double quantity,
    required String paymentMethod,
    required String deliveryLocation,
    Map<String, dynamic>? coordinates,
  }) async {
    // التحقق من البيانات أولاً
    if (!_validateRequestData(company, quantity, paymentMethod, deliveryLocation)) {
      return false;
    }

    // التحقق من الاتصال بالخادم
    final connection = await checkServerConnection();
    if (!connection['connected']) {
      _error = 'فشل في الاتصال بالخادم: ${connection['error']}';
      notifyListeners();
      return false;
    }

    // إنشاء الطلب
    return await createRequest(
      company: company,
      quantity: quantity,
      paymentMethod: paymentMethod,
      deliveryLocation: deliveryLocation,
      coordinates: coordinates,
    );
  }

  // التحقق من صحة البيانات
  bool _validateRequestData(
    String company,
    double quantity,
    String paymentMethod,
    String deliveryLocation,
  ) {
    if (company.isEmpty) {
      _error = 'يرجى اختيار الشركة';
      notifyListeners();
      return false;
    }

    if (quantity <= 0) {
      _error = 'الكمية يجب أن تكون أكبر من الصفر';
      notifyListeners();
      return false;
    }

    if (paymentMethod.isEmpty) {
      _error = 'يرجى اختيار طريقة الدفع';
      notifyListeners();
      return false;
    }

    if (deliveryLocation.isEmpty) {
      _error = 'يرجى إدخال موقع التوصيل';
      notifyListeners();
      return false;
    }

    return true;
  }

  // دالة التحقق من الاتصال
  Future<Map<String, dynamic>> checkServerConnection() async {
    try {
      print('🔍 التحقق من اتصال الخادم...');
      
      final connection = await _repository.testConnection();
      
      return {
        'connected': connection['success'] == true,
        'message': connection['message'] ?? 'الاتصال نشط',
        'timestamp': DateTime.now().toString()
      };
    } catch (e) {
      print('❌ فشل في التحقق: $e');
      return {
        'connected': false,
        'error': 'فشل في التحقق: ${e.toString()}',
        'timestamp': DateTime.now().toString()
      };
    }
  }

  Future<bool> uploadAramcoInvoiceFile(String orderId, File invoiceFile) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('📤 جاري رفع فاتورة أرامكو للطلب: $orderId على Firebase...');

      // 1. رفع الملف إلى Firebase Storage
      final fileName = basename(invoiceFile.path);
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('aramco_invoices/$orderId/${DateTime.now().millisecondsSinceEpoch}_$fileName');

      print('📍 مسار التخزين: aramco_invoices/$orderId/$fileName');
      
      final uploadTask = await storageRef.putFile(invoiceFile);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      print('✅ تم رفع الفاتورة بنجاح: $downloadUrl');

      // 2. ✅ الآن _firestore لن يكون null لأنه تم تهيئته مباشرة
      await _firestore
          .collection('fuel_transfers')
          .doc(orderId)
          .update({
            'invoice_url': downloadUrl,
            'invoice_uploaded_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          });

      print('📝 تم تحديث رابط الفاتورة في Firestore');

      // 3. تحديث الطلب في القائمة
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        final updatedOrder = _orders[index].copyWith(
          invoiceUrl: downloadUrl,
          invoiceUploadedAt: DateTime.now(),
        );
        _orders[index] = updatedOrder;
        print('✅ تم تحديث الطلب بعد رفع الفاتورة');
      }

      // 4. تحديث الطلب الحالي
      if (_currentRequest?.id == orderId) {
        _currentRequest = _currentRequest?.copyWith(
          invoiceUrl: downloadUrl,
          invoiceUploadedAt: DateTime.now(),
        );
      }

      return true;
    } catch (e) {
      _error = 'فشل في رفع الفاتورة: ${e.toString()}';
      print('❌ خطأ في رفع الفاتورة: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadAramcoInvoiceUrl(String orderId, String invoiceUrl) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔗 جاري ربط فاتورة أرامكو للطلب: $orderId');
      print('📎 الرابط: $invoiceUrl');

      // 1. ✅ الآن _firestore لن يكون null لأنه تم تهيئته مباشرة
      await _firestore
          .collection('fuel_transfers')
          .doc(orderId)
          .update({
            'invoice_url': invoiceUrl,
            'invoice_uploaded_at': FieldValue.serverTimestamp(),
            'updated_at': FieldValue.serverTimestamp(),
          });

      print('📝 تم تحديث رابط الفاتورة في Firestore');

      // 2. تحديث الطلب في القائمة
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        final updatedOrder = _orders[index].copyWith(
          invoiceUrl: invoiceUrl,
          invoiceUploadedAt: DateTime.now(),
        );
        _orders[index] = updatedOrder;
        print('✅ تم تحديث الطلب بعد ربط الفاتورة');
      }

      // 3. تحديث الطلب الحالي
      if (_currentRequest?.id == orderId) {
        _currentRequest = _currentRequest?.copyWith(
          invoiceUrl: invoiceUrl,
          invoiceUploadedAt: DateTime.now(),
        );
      }

      return true;
    } catch (e) {
      _error = 'فشل في ربط الفاتورة: ${e.toString()}';
      print('❌ خطأ في ربط الفاتورة: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // تحديث حالة الطلب
  Future<bool> updateOrderStatus({
    required String orderId,
    required String status,
    String? notes,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🔄 جاري تحديث حالة الطلب $orderId إلى: $status');
      
      final updatedOrder = await _repository.updateStatus(
        orderId: orderId,
        status: status,
        notes: notes,
      );

      // تحديث الطلب في القائمة
      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index != -1) {
        _orders[index] = updatedOrder;
        print('✅ تم تحديث حالة الطلب بنجاح');
      }
      
      _currentRequest = updatedOrder;

      return true;
    } catch (e) {
      _error = 'فشل في تحديث الحالة: ${e.toString()}';
      print('❌ خطأ في تحديث الحالة: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // إلغاء الطلب
  Future<bool> cancelOrder(String orderId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('🗑️ جاري إلغاء الطلب: $orderId');
      
      final success = await _repository.cancelRequest(orderId);
      
      if (success) {
        _orders.removeWhere((order) => order.id == orderId);
        if (_currentRequest?.id == orderId) {
          _currentRequest = null;
        }
        print('✅ تم إلغاء الطلب بنجاح');
      } else {
        print('❌ فشل في إلغاء الطلب من الخادم');
      }

      return success;
    } catch (e) {
      _error = 'فشل في إلغاء الطلب: ${e.toString()}';
      print('❌ خطأ في إلغاء الطلب: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // جلب تفاصيل طلب محدد
  Future<void> fetchOrderDetails(String orderId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      print('📋 جاري جلب تفاصيل الطلب: $orderId');
      
      _currentRequest = await _repository.getRequestDetails(orderId);
      
      print('✅ تم جلب تفاصيل الطلب بنجاح');
    } catch (e) {
      _error = 'فشل في جلب التفاصيل: ${e.toString()}';
      print('❌ خطأ في جلب التفاصيل: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // جلب الإحصائيات
  Future<Map<String, dynamic>?> fetchStats() async {
    try {
      print('📊 جاري جلب الإحصائيات...');
      
      final stats = await _repository.getStats();
      
      print('✅ تم جلب الإحصائيات بنجاح');
      return stats;
    } catch (e) {
      _error = 'فشل في جلب الإحصائيات: ${e.toString()}';
      print('❌ خطأ في جلب الإحصائيات: $e');
      return null;
    }
  }

  // جلب طلب محدد من القائمة المحلية
  FuelTransferRequest? getOrderById(String orderId) {
    try {
      return _orders.firstWhere(
        (order) => order.id == orderId,
      );
    } catch (e) {
      return null;
    }
  }

  // تحديث طلب محلي (للتحديثات الفورية)
  void updateOrderLocally(FuelTransferRequest updatedOrder) {
    final index = _orders.indexWhere((order) => order.id == updatedOrder.id);
    if (index != -1) {
      _orders[index] = updatedOrder;
      print('🔄 تم تحديث الطلب محلياً: ${updatedOrder.id}');
      notifyListeners();
    }
  }

  // إضافة طلب جديد محلياً
  void addOrderLocally(FuelTransferRequest newOrder) {
    _orders.insert(0, newOrder);
    print('➕ تم إضافة طلب جديد محلياً: ${newOrder.id}');
    notifyListeners();
  }

  // مسح الخطأ
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // مسح البيانات
  void clearData() {
    _orders.clear();
    _currentRequest = null;
    _error = null;
    notifyListeners();
  }

  // تحديث حالة التحميل
  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // التحقق من وجود طلبات
  bool get hasOrders => _orders.isNotEmpty;

  // الحصول على عدد الطلبات حسب الحالة
  int getOrdersCountByStatus(String status) {
    return _orders.where((order) => order.status.name == status).length;
  }

  // الحصول على الطلبات حسب الحالة
  List<FuelTransferRequest> getOrdersByStatus(String status) {
    if (status == 'all') return _orders;
    return _orders.where((order) => order.status.name == status).toList();
  }

  // فحص حالة التطبيق
  Future<Map<String, dynamic>> checkAppStatus() async {
    print('🔍 فحص حالة التطبيق بالكامل...');
    
    final results = {
      'provider_initialized': _repository != null && _apiService != null,
      'has_orders': _orders.isNotEmpty,
      'last_error': _error,
      'is_loading': _isLoading,
      'current_request': _currentRequest != null,
      'orders_count': _orders.length,
      'timestamp': DateTime.now().toString(),
    };
    
    print('📊 نتائج الفحص: $results');
    return results;
  }

  // دالة مساعدة للرفع باستخدام FirebaseStorageService
  Future<bool> uploadInvoiceUsingService(String orderId, File invoiceFile) async {
    try {
      print('🔄 استخدام FirebaseStorageService لرفع الفاتورة...');
      
      // يمكنك استدعاء FirebaseStorageService هنا
      // final url = await FirebaseStorageService.uploadFileToFirebase(invoiceFile, ...);
      
      // أو استخدام الدالة الحالية
      return await uploadAramcoInvoiceFile(orderId, invoiceFile);
    } catch (e) {
      print('❌ خطأ في رفع الفاتورة باستخدام الخدمة: $e');
      return false;
    }
  }
}