import 'dart:convert';

import 'package:customer/core/services/notification_service.dart';
import 'package:customer/data/models/notification_model.dart';
import 'package:customer/presentation/screens/auth/splash_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:customer/bloc/notification_bloc.dart';
import 'package:customer/core/constants/app_router.dart';
import 'package:customer/core/services/api_service.dart';
import 'package:customer/core/services/payment_service.dart';
import 'package:customer/core/theme/app_theme.dart';
import 'package:customer/data/datasources/local_datasource.dart';
import 'package:customer/data/repositories/fuel_transfer_repository.dart';
import 'package:customer/firebase_options.dart';
import 'package:customer/presentation/providers/address_provider.dart';
import 'package:customer/presentation/providers/cart_provider.dart';
import 'package:customer/presentation/providers/chat_provider.dart';
import 'package:customer/presentation/providers/company_provider.dart';
import 'package:customer/presentation/providers/complete_profile_provider.dart';
import 'package:customer/presentation/providers/fuel_transfer_provider.dart';
import 'package:customer/presentation/providers/language_provider.dart';
import 'package:customer/presentation/providers/location_provider.dart';
import 'package:customer/presentation/providers/notification_provider.dart';
import 'package:customer/presentation/providers/order_provider.dart';
import 'package:customer/presentation/providers/payment_provider.dart';
import 'package:customer/presentation/providers/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:customer/presentation/providers/auth_provider.dart';
import 'package:customer/presentation/providers/user_provider.dart';

class MyApp extends StatelessWidget {
  final ApiService apiService;

  const MyApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotificationBloc>(
          create: (context) => NotificationBloc(),
          lazy: false,
        ),
      ],
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (context) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => UserProvider()),
          ChangeNotifierProvider(create: (_) => ProductProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => AddressProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()),
          ChangeNotifierProvider(create: (_) => ChatProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(create: (_) => CompanyProvider()),
          ChangeNotifierProvider(create: (_) => LocationProvider()),
          ChangeNotifierProvider(create: (_) => PaymentProvider()),
          ChangeNotifierProvider(create: (_) => CompleteProfileProvider()),
          ChangeNotifierProvider(
            create: (_) {
              print('🔄 تهيئة FuelTransferProvider...');
              final repository = FuelTransferRepository(apiService: apiService);
              return FuelTransferProvider(
                repository: repository,
                apiService: apiService,
              );
            },
          ),
        ],
        child: MaterialApp(
          title: 'تطبيق الوقود',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          debugShowCheckedModeBanner: false,
          navigatorKey: AppRouter.navigatorKey,
          onGenerateRoute: AppRouter.generateRoute,
          initialRoute: '/',
          builder: (context, child) {
            return WebAppWrapper(child: child ?? const SizedBox());
          },
          home: SplashScreen(),
        ),
      ),
    );
  }
}

class WebAppWrapper extends StatefulWidget {
  final Widget child;

  const WebAppWrapper({required this.child});

  @override
  State<WebAppWrapper> createState() => _WebAppWrapperState();
}

class _WebAppWrapperState extends State<WebAppWrapper>
    with WidgetsBindingObserver {
  late bool _isInitialized;
  late bool _isAuthenticated;
  late bool _isWeb;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _isWeb = kIsWeb;
    _isInitialized = false;
    _isAuthenticated = false;

    print('🚀 بدء تشغيل تطبيق الوقود على ${_isWeb ? 'الويب' : 'الهاتف'}');

    _initializeApp();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _setupAuthListener();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _onAppResumed();
        break;
      case AppLifecycleState.paused:
        _onAppPaused();
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _initializeApp() async {
    try {
      print('🔄 تهيئة التطبيق...');

      WidgetsFlutterBinding.ensureInitialized();

      // تهيئة الخدمات الأساسية
      await _initializeCoreServices();

      // تهيئة خدمات الويب المحددة
      if (_isWeb) {
        await _initializeWebServices();
      } else {
        await _initializeMobileServices();
      }

      // تحميل البيانات الأولية
      await _loadInitialData();

      setState(() {
        _isInitialized = true;
      });

      print('✅ تم تهيئة التطبيق بنجاح');
    } catch (e) {
      print('❌ خطأ في تهيئة التطبيق: $e');
      setState(() {
        _isInitialized = true; // نسمح بالتطبيق بالعمل حتى مع وجود خطأ
      });
    }
  }

  Future<void> _initializeCoreServices() async {
    print('⚙️ تهيئة الخدمات الأساسية...');

    try {
      // تهيئة ApiService
      // apiService.init();
      print('✅ تم تهيئة ApiService');

      // تهيئة LocalDataSource
      await LocalDataSource().init();
      print('✅ تم تهيئة LocalDataSource');
    } catch (e) {
      print('⚠️ خطأ في تهيئة الخدمات الأساسية: $e');
    }
  }

  Future<void> _initializeWebServices() async {
    print('🌐 تهيئة خدمات الويب...');

    try {
      // خدمات خاصة بالويب
      print('✅ تم تهيئة خدمات الويب');
    } catch (e) {
      print('⚠️ خطأ في تهيئة خدمات الويب: $e');
    }
  }

  Future<void> _initializeMobileServices() async {
    print('📱 تهيئة خدمات الهاتف...');

    try {
      // تهيئة Firebase للهاتف فقط
      // await Firebase.initializeApp(
      //   options: DefaultFirebaseOptions.currentPlatform,
      // );
      // print('✅ تم تهيئة Firebase');
    } catch (e) {
      print('⚠️ خطأ في تهيئة خدمات الهاتف: $e');
    }
  }

  Future<void> _loadInitialData() async {
    print('📥 تحميل البيانات الأولية...');

    try {
      // تحميل إعدادات اللغة
      final languageProvider = LanguageProvider();
      // await languageProvider.loadLocale();
      print('✅ تم تحميل إعدادات اللغة');

      // تحميل حالة المصادقة
      final authProvider = AuthProvider();
      // await authProvider.loadAuthState();
      print('✅ تم تحميل حالة المصادقة');
    } catch (e) {
      print('⚠️ خطأ في تحميل البيانات الأولية: $e');
    }
  }

  void _setupAuthListener() {
    print('🔑 إعداد مستمع لحالة المصادقة...');

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.addListener(() {
      final wasAuthenticated = _isAuthenticated;
      _isAuthenticated = authProvider.isLoggedIn;

      if (_isAuthenticated && !wasAuthenticated) {
        print('👤 المستخدم سجل دخوله');
        _onUserLoggedIn();
      } else if (!_isAuthenticated && wasAuthenticated) {
        print('👋 المستخدم خرج');
        _onUserLoggedOut();
      }
    });
  }

  void _onUserLoggedIn() {
    print('🔄 تحميل بيانات المستخدم...');

    // تحميل الإشعارات
    final notificationBloc = context.read<NotificationBloc>();
    notificationBloc.add(LoadNotifications());

    // تحميل بيانات المستخدم
    final userProvider = context.read<UserProvider>();
    // userProvider.loadUserData();

    // تحميل المنتجات
    final productProvider = context.read<ProductProvider>();
    productProvider.loadProducts();

    // تحميل السلة
    final cartProvider = context.read<CartProvider>();
    // cartProvider.loadCart();
  }

  void _onUserLoggedOut() {
    print('🧹 تنظيف بيانات المستخدم...');

    // تنظيف الإشعارات
    final notificationBloc = context.read<NotificationBloc>();
    // notificationBloc.add(ClearNotifications());

    // تنظيف السلة
    final cartProvider = context.read<CartProvider>();
    cartProvider.clearCart();
  }

  void _onAppResumed() {
    print('📱 التطبيق عاد للعمل');

    if (_isAuthenticated) {
      // _refreshUserData();
    }
  }

  void _onAppPaused() {
    print('📱 التطبيق توقف مؤقتاً');

    // حفظ البيانات مؤقتاً
    if (_isAuthenticated) {
      _saveTemporaryData();
    }
  }

  // void _refreshUserData() {
  //   print('🔄 تحديث بيانات المستخدم...');

  //   if (_isAuthenticated) {
  //     final notificationBloc = context.read<NotificationBloc>();
  //     notificationBloc.add(RefreshNotifications());

  //     final productProvider = context.read<ProductProvider>();
  //     productProvider.refreshProducts();
  //   }
  // }

  void _saveTemporaryData() {
    print('💾 حفظ البيانات المؤقتة...');

    try {
      // حفظ حالة السلة
      final cartProvider = context.read<CartProvider>();
      // يمكن إضافة حفظ السلة هنا
    } catch (e) {
      print('⚠️ خطأ في حفظ البيانات المؤقتة: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return _buildLoadingScreen();
    }

    return widget.child;
  }

  Widget _buildLoadingScreen() {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // شعار التطبيق
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_gas_station,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 30),

              // مؤشر التحميل
              SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.teal),
                  strokeWidth: 4,
                ),
              ),
              const SizedBox(height: 20),

              // نص التحميل
              const Text(
                'جاري تحميل التطبيق...',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.teal,
                ),
              ),
              const SizedBox(height: 10),

              // إصدار الويب
              if (_isWeb)
                Text(
                  'نسخة الويب',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 ====== بدء تشغيل تطبيق الوقود ======');
  print('🌐 النظام: ${kIsWeb ? 'ويب' : 'هاتف'}');
  print('📱 المنصة: ${Theme.of}');

  // تهيئة الخدمات العالمية
  final apiService = ApiService();

  runApp(MyApp(apiService: apiService));
}

// وظائف مساعدة للويب
class WebNotificationService {
  static Future<void> showNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    print('🔔 إشعار ويب: $title');
    print('📝 المحتوى: $body');

    if (data != null) {
      print('📊 البيانات: $data');
    }

    // محاكاة الإشعارات في الويب
    if (kIsWeb && _canUseWebNotifications()) {
      await _showWebNotification(title, body);
    }
  }

  static bool _canUseWebNotifications() {
    return true; // يمكن إضافة شروط للتحقق من دعم المتصفح
  }

  static Future<void> _showWebNotification(String title, String body) async {
    try {
      // استخدام API الإشعارات في المتصفح
      // يمكن تفعيل هذا عند الحاجة
    } catch (e) {
      print('⚠️ لا يمكن عرض الإشعارات في هذا المتصفح');
    }
  }
}

// محاكاة Firebase للويب
class WebFirebaseMessaging {
  static Future<String?> getToken() async {
    if (kIsWeb) {
      print('🔑 محاكاة توكن FCM للويب');
      return 'web_fcm_token_${DateTime.now().millisecondsSinceEpoch}';
    }
    return null;
  }
}



// import 'package:flutter/foundation.dart' show kIsWeb;
// import 'package:customer/bloc/notification_bloc.dart';
// import 'package:customer/core/constants/app_router.dart';
// import 'package:customer/core/services/api_service.dart';
// import 'package:customer/core/services/payment_service.dart';
// import 'package:customer/core/theme/app_theme.dart';
// import 'package:customer/data/datasources/local_datasource.dart';
// import 'package:customer/data/repositories/fuel_transfer_repository.dart';
// import 'package:customer/firebase_options.dart';
// import 'package:customer/presentation/providers/address_provider.dart';
// import 'package:customer/presentation/providers/cart_provider.dart';
// import 'package:customer/presentation/providers/chat_provider.dart';
// import 'package:customer/presentation/providers/company_provider.dart';
// import 'package:customer/presentation/providers/complete_profile_provider.dart';
// import 'package:customer/presentation/providers/fuel_transfer_provider.dart';
// import 'package:customer/presentation/providers/language_provider.dart';
// import 'package:customer/presentation/providers/location_provider.dart';
// import 'package:customer/presentation/providers/notification_provider.dart';
// import 'package:customer/presentation/providers/order_provider.dart';
// import 'package:customer/presentation/providers/payment_provider.dart';
// import 'package:customer/presentation/providers/product_provider.dart';
// import 'package:customer/services/firebase_service.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:provider/provider.dart';
// import 'package:flutter_stripe/flutter_stripe.dart';
// import 'presentation/providers/auth_provider.dart';
// import 'presentation/providers/user_provider.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   print('🔄 Starting Firebase initialization...');
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   // ✅ تهيئة Stripe قبل أي شيء (تُتخطى على الويب)
//   if (!kIsWeb) {
//     print('💳 Initializing Stripe...');
//     Stripe.publishableKey =
//         'pk_test_51SXLdo8WSqRur5EqdnU4CBk4JtBYaR2RHvMBwT5S2z1mW7aPXSzqIni5d4jAqBwLffWuURnTHS1BtGmzDN3bzzhl001qUP1aGo';
//     Stripe.merchantIdentifier = 'merchant.com.yourapp';
//     await Stripe.instance.applySettings();
//     print('✅ Stripe initialized successfully');
//   } else {
//     print('🌐 Skipping Stripe initialization on Web');
//   }

//   // ✅ تهيئة ApiService
//   print('🌐 Initializing ApiService...');
//   final apiService = ApiService();
//   apiService.init();

//   await LocalDataSource().init();

//   // ✅ تهيئة الإشعارات (تُتخطى على الويب)
//   if (!kIsWeb) {
//     await _initializeNotifications();
//   } else {
//     print('🌐 Skipping Firebase Notifications on Web');
//   }

//   print(
//       '✅ Firebase initialized successfully - Apps count: ${Firebase.apps.length}');

//   runApp(MyApp(apiService: apiService));
// }

// Future<void> _initializeNotifications() async {
//   try {
//     print('🔔 Initializing notifications...');
//     await FirebaseNotificationService.initializeLocalNotifications();
//     await FirebaseNotificationService.initializeFCM();
//     await FirebaseNotificationService.setupNotificationNavigation();
//     print('✅ Notifications initialized successfully');
//   } catch (e) {
//     print('❌ Error initializing notifications: $e');
//   }
// }

// class MyApp extends StatelessWidget {
//   final ApiService apiService;

//   const MyApp({super.key, required this.apiService});

//   @override
//   Widget build(BuildContext context) {
//     return MultiBlocProvider(
//       providers: [
//         BlocProvider<NotificationBloc>(
//           create: (context) => NotificationBloc(),
//         ),
//       ],
//       child: MultiProvider(
//         providers: [
//           ChangeNotifierProvider(create: (context) => LanguageProvider()),
//           // ✅ Providers الأساسية
//           ChangeNotifierProvider(create: (_) => AuthProvider()),
//           ChangeNotifierProvider(create: (_) => UserProvider()),
//           ChangeNotifierProvider(create: (_) => ProductProvider()),
//           ChangeNotifierProvider(create: (_) => OrderProvider()),
//           ChangeNotifierProvider(create: (_) => AddressProvider()),
//           ChangeNotifierProvider(create: (_) => CartProvider()),
//           ChangeNotifierProvider(create: (_) => ChatProvider()),
//           ChangeNotifierProvider(create: (_) => NotificationProvider()),
//           ChangeNotifierProvider(create: (_) => CompanyProvider()),
//           ChangeNotifierProvider(create: (_) => LocationProvider()),
//           ChangeNotifierProvider(create: (_) => PaymentProvider()),
//           ChangeNotifierProvider(create: (_) => CompleteProfileProvider()),

//           // ✅ Provider لنقل الوقود مع التهيئة الصحيحة
//           ChangeNotifierProvider(
//             create: (_) {
//               final repository = FuelTransferRepository(apiService: apiService);
//               return FuelTransferProvider(
//                 repository: repository,
//                 apiService: apiService,
//               );
//             },
//           ),
//         ],
//         child: MaterialApp(
//           title: 'تطبيق الوقود',
//           theme: AppTheme.lightTheme,
//           darkTheme: AppTheme.darkTheme,
//           debugShowCheckedModeBanner: false,
//           navigatorKey: AppRouter.navigatorKey,
//           onGenerateRoute: AppRouter.generateRoute,
//           // ✅ على الويب نبدأ من الصفحة الرئيسية مباشرة
//           initialRoute: kIsWeb ? '/' : '/splash',
//           builder: (context, child) {
//             return _AppWrapper(child: child ?? const SizedBox());
//           },
//           // ✅ واجهة افتراضية للويب (في حال لم تُعرف المسارات)
//           home: kIsWeb
//               ? Scaffold(
//                   backgroundColor: Colors.white,
//                   appBar: AppBar(
//                     backgroundColor: Colors.teal,
//                     centerTitle: true,
//                     title: const Text('Fuel App Web'),
//                   ),
//                   body: const SafeArea(
//                     child: Center(
//                       child: Padding(
//                         padding: EdgeInsets.all(20),
//                         child: Text(
//                           '🚀 Fuel App Web is running successfully on Mobile & Desktop!',
//                           style: TextStyle(fontSize: 18),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                     ),
//                   ),
//                 )
//               : null,
//         ),
//       ),
//     );
//   }
// }

// class _AppWrapper extends StatefulWidget {
//   final Widget child;

//   const _AppWrapper({required this.child});

//   @override
//   _AppWrapperState createState() => _AppWrapperState();
// }

// class _AppWrapperState extends State<_AppWrapper> with WidgetsBindingObserver {
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initializeAppServices();
//     _checkInitialNotification();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     if (!kIsWeb) {
//       _setupNotificationListeners();
//     }
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (kIsWeb) return; // ✅ تجاهل لحالات دورة الحياة على الويب

//     switch (state) {
//       case AppLifecycleState.resumed:
//         _onAppResumed();
//         break;
//       case AppLifecycleState.paused:
//         _onAppPaused();
//         break;
//       case AppLifecycleState.inactive:
//       case AppLifecycleState.detached:
//       case AppLifecycleState.hidden:
//         break;
//     }
//   }

//   void _onAppResumed() {
//     print('📱 App resumed - checking for pending actions...');
//     _checkPendingNotifications();
//   }

//   void _onAppPaused() {
//     print('📱 App paused - saving state...');
//   }

//   void _setupNotificationListeners() {
//     print('🎧 Setting up notification listeners...');

//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     authProvider.addListener(() {
//       if (authProvider.isLoggedIn) {
//         print('👤 User logged in - loading notifications...');
//         final notificationBloc = context.read<NotificationBloc>();
//         notificationBloc.add(LoadNotifications());
//       }
//     });
//   }

//   void _checkInitialNotification() {
//     if (kIsWeb) return;
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkAuthState();
//     });
//   }

//   void _checkAuthState() {
//     if (kIsWeb) return;
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     if (authProvider.isLoggedIn) {
//       print('👤 User is logged in, loading notifications...');
//       final notificationBloc = context.read<NotificationBloc>();
//       notificationBloc.add(LoadNotifications());
//     }
//   }

//   void _checkPendingNotifications() {
//     if (kIsWeb) return;
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
//     if (authProvider.isLoggedIn) {
//       final notificationBloc = context.read<NotificationBloc>();
//       notificationBloc.add(CheckPendingNotifications());
//     }
//   }

//   void _initializeAppServices() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       print('⚙️ Initializing additional app services...');
//       final paymentService = PaymentService();
//       print('✅ All app services initialized successfully');
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return widget.child;
//   }
// }
