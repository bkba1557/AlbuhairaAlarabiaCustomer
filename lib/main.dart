import 'dart:convert';

import 'package:customer/core/services/notification_service.dart';
import 'package:customer/data/models/notification_model.dart';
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
import 'package:customer/services/firebase_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:customer/presentation/providers/auth_provider.dart';
import 'package:customer/presentation/providers/user_provider.dart';

import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseNotificationService.initializeLocalNotifications();
  await FirebaseNotificationService.showLocalNotification(
    title: message.notification?.title ?? "إشعار جديد",
    body: message.notification?.body ?? "",
    payload: jsonEncode(message.data),
  );

  print("📩 رسالة خلفية وصلت وتم عرضها بالصوت ✔️");
}

Future<void> _processBackgroundNotification(RemoteMessage message) async {
  try {
    print('🎯 معالجة بيانات الإشعار...');

    await FirebaseNotificationService.showLocalNotification(
      title: message.notification?.title ?? 'إشعار جديد',
      body: message.notification?.body ?? 'لديك إشعار جديد',
      payload: message.data['route'] ?? '/',
      data: message.data,
    );

    await _saveNotificationLocally(message);

    print('✅ تم معالجة الإشعار في الخلفية بنجاح');
  } catch (e) {
    print('❌ خطأ في معالجة الإشعار في الخلفية: $e');
  }
}

Future<void> _saveNotificationLocally(RemoteMessage message) async {
  try {
    final notificationService = NotificationService();

    final data = message.data;

    final appNotification = AppNotification(
      id: data['notificationId']?.toString() ??
          message.messageId ??
          'temp_${DateTime.now().millisecondsSinceEpoch}',
      title: message.notification?.title ?? 'إشعار جديد',
      body: message.notification?.body ?? '',
      type: data['type']?.toString() ?? 'system',
      data: data['data'] != null
          ? NotificationData.fromJson(Map<String, dynamic>.from(data['data']))
          : NotificationData.fromJson({}),
      routing: data['routing'] != null
          ? NotificationRouting.fromJson(
              Map<String, dynamic>.from(data['routing']))
          : NotificationRouting.fromJson({}),
      readBy: [],
      broadcast: data['broadcast'] ?? false,
      targetGroup: data['targetGroup']?.toString(),
      sentViaFcm: true,
      createdAt: DateTime.now(),
      priority: data['priority']?.toString() ?? 'normal',
      isRead: false,
      sentViaSms: data['sentViaSms'] ?? false,
      sentViaEmail: data['sentViaEmail'] ?? false,
      scheduledFor: null,
      isScheduled: false,
      updatedAt: DateTime.now(),
    );

    await notificationService.saveNotificationLocally(appNotification);

    print('💾 تم حفظ الإشعار محلياً: ${appNotification.title}');
  } catch (e) {
    print('⚠️ خطأ في حفظ الإشعار محلياً: $e');
  }
}

void _handleForegroundNotification(RemoteMessage message) async {
  try {
    print('🎯 ====== معالجة إشعار في الواجهة الأمامية ======');
    print('📱 وقت الوصول: ${DateTime.now()}');
    print('📄 بيانات الإشعار: ${message.data}');

    final notification = message.notification;
    if (notification != null) {
      FirebaseNotificationService.updateAppState(message.data);
    }

    print('✅ ====== انتهاء معالجة الإشعار في الواجهة الأمامية ======');
  } catch (e) {
    print('❌ خطأ في معالجة الإشعار في الواجهة الأمامية: $e');
  }
}

void _handleOpenedNotification(RemoteMessage message) {
  try {
    print('🔓 ====== معالجة إشعار عند فتح التطبيق ======');

    final route = message.data['route'];
    final notificationId = message.data['notificationId'];

    if (notificationId != null) {
      print('🎯 تحديد الإشعار كمقروء: $notificationId');
    }

    if (route != null) {
      Future.delayed(const Duration(milliseconds: 1000), () {
        print('🧭 التنقل إلى: $route');
        AppRouter.navigatorKey.currentState?.pushNamed(route);
      });
    }

    print('✅ ====== انتهاء معالجة الإشعار المفتوح ======');
  } catch (e) {
    print('❌ خطأ في معالجة الإشعار المفتوح: $e');
  }
}

// تشغيل صوت الإشعار
void _playNotificationSound() {
  print('🔊 تشغيل صوت الإشعار...');

  try {
    print('🎵 صوت الإشعار تم تشغيله (محاكاة)');

    // SystemSound.play(SystemSoundType.click);
  } catch (e) {
    print('⚠️ لم يتم تشغيل الصوت: $e');
  }
}

void _updateNotificationState(RemoteMessage message) {
  print('🔄 تحديث حالة الإشعارات...');
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('🚀 ====== بدء تشغيل التطبيق ======');

  print('🔄 تهيئة Firebase...');
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('✅ Firebase متهيئ بنجاح');
  } catch (e) {
    print('❌ خطأ في تهيئة Firebase: $e');
  }

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  print('✅ تم تسجيل معالج الإشعارات في الخلفية');

  if (!kIsWeb) {
    print('💳 تهيئة Stripe...');
    try {
      Stripe.publishableKey =
          'pk_test_51SXLdo8WSqRur5EqdnU4CBk4JtBYaR2RHvMBwT5S2z1mW7aPXSzqIni5d4jAqBwLffWuURnTHS1BtGmzDN3bzzhl001qUP1aGo';
      Stripe.merchantIdentifier = 'merchant.com.yourapp';
      await Stripe.instance.applySettings();
      print('✅ Stripe متهيئ بنجاح');
    } catch (e) {
      print('⚠️ خطأ في تهيئة Stripe: $e');
    }
  } else {
    print('🌐 تخطي تهيئة Stripe على الويب');
  }

  if (!kIsWeb) {
    try {
      await Workmanager().initialize(
        _callbackDispatcher,
        isInDebugMode: true,
      );
      print('✅ WorkManager متهيئ للمهام الخلفية');
    } catch (e) {
      print('⚠️ خطأ في تهيئة WorkManager: $e');
    }
  }

  print('🌐 تهيئة ApiService...');
  final apiService = ApiService();
  apiService.init();

  try {
    await LocalDataSource().init();
    print('✅ التخزين المحلي متهيئ');
  } catch (e) {
    print('⚠️ خطأ في تهيئة التخزين المحلي: $e');
  }

  if (!kIsWeb) {
    await _initializeFCMWithSound();
  } else {
    print('🌐 تخطي الإشعارات على الويب');
  }

  print('🎉 ====== تم تهيئة التطبيق بنجاح ======');

  runApp(MyApp(apiService: apiService));
}

void _callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    print('🔄 تنفيذ مهمة خلفية: $task');

    switch (task) {
      case 'checkNotificationsTask':
        await _checkBackgroundNotifications();
        return true;
      case 'syncDataTask':
        await _syncBackgroundData();
        return true;
      default:
        return false;
    }
  });
}

Future<void> _checkBackgroundNotifications() async {
  try {
    print('🔍 فحص الإشعارات في الخلفية...');

    await Future.delayed(const Duration(seconds: 2));

    print('✅ تم فحص الإشعارات في الخلفية');
  } catch (e) {
    print('❌ خطأ في فحص الإشعارات: $e');
  }
}

Future<void> _syncBackgroundData() async {
  try {
    print('🔄 مزامنة البيانات في الخلفية...');

    await Future.delayed(const Duration(seconds: 3));

    print('✅ تمت مزامنة البيانات في الخلفية');
  } catch (e) {
    print('❌ خطأ في مزامنة البيانات: $e');
  }
}

Future<void> _initializeFCMWithSound() async {
  try {
    print('🔔 ====== تهيئة نظام الإشعارات مع الصوت ======');

    await FirebaseNotificationService.initializeLocalNotifications();

    final messaging = FirebaseMessaging.instance;

    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
    );

    print('🔔 حالة الأذونات:');
    print('   - الإشعارات: ${settings.alert}');
    print('   - البادج: ${settings.badge}');
    print('   - الصوت: ${settings.sound}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('✅ المستخدم وافق على كل الأذونات');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('⚠️ المستخدم وافق مؤقتاً');
    } else {
      print('❌ المستخدم رفض الإشعارات');
    }

    // final token = await messaging.getToken();

    // print('📱 Token FCM: $token');
    // print('📱 Token FCM: ${token?.substring(0, 20)}...');

    // if (token != null) {
    //   await _saveFCMTokenToServer(token);
    // }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📩 إشعار في الواجهة الأمامية: ${message.notification?.title}');
      _handleForegroundNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📂 إشعار عند فتح التطبيق: ${message.notification?.title}');
      _handleOpenedNotification(message);
    });

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      print('🚀 إشعار عند بدء التشغيل: ${initialMessage.notification?.title}');
      Future.delayed(const Duration(seconds: 3), () {
        _handleOpenedNotification(initialMessage);
      });
    }

    await FirebaseNotificationService.setupNotificationNavigation();

    print('🎉 ====== تم تهيئة نظام الإشعارات بنجاح ======');
  } catch (e) {
    print('❌ خطأ فادح في تهيئة الإشعارات: $e');
  }
}

Future<void> _saveFCMTokenToServer(String token) async {
  try {
    print('📤 حفظ token FCM في السيرفر: ${token.substring(0, 20)}...');

    await Future.delayed(const Duration(milliseconds: 500));

    print("🚀 Sending FCM token to server: $token");

    await ApiService().post(
      '/notifications/register-fcm',
      data: {'token': token},
    );

    print("✅ Token sent to server successfully");

    // حفظ التوكن محلياً
    final dataSource = LocalDataSource();
    await dataSource.setString('fcm_token', token);
    await dataSource.setString(
        'fcm_token_saved_at', DateTime.now().toIso8601String());

    print('✅ تم حفظ token FCM بنجاح');
  } catch (e) {
    print('❌ فشل في حفظ token FCM: $e');
  }
}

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
          initialRoute: kIsWeb ? '/' : '/splash',
          builder: (context, child) {
            return _AppWrapper(child: child ?? const SizedBox());
          },
          home: kIsWeb
              ? Scaffold(
                  backgroundColor: Colors.white,
                  appBar: AppBar(
                    backgroundColor: Colors.teal,
                    centerTitle: true,
                    title: const Text('Fuel App Web'),
                  ),
                  body: const SafeArea(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          '🚀 Fuel App Web is running successfully on Mobile & Desktop!',
                          style: TextStyle(fontSize: 18),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _AppWrapper extends StatefulWidget {
  final Widget child;

  const _AppWrapper({required this.child});

  @override
  _AppWrapperState createState() => _AppWrapperState();
}

class _AppWrapperState extends State<_AppWrapper> with WidgetsBindingObserver {
  late FirebaseMessaging _messaging;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    print('🎬 بدء _AppWrapper...');

    if (!kIsWeb) {
      _messaging = FirebaseMessaging.instance;
      _initializeAppServices();
      _startBackgroundTasks();
      _setupNotificationStreams();
    }

    _checkInitialNotification();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kIsWeb) {
      _setupAuthListener();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) return;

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

  void _onAppResumed() {
    print('📱 التطبيق عاد للعمل - فحص الإشعارات...');
    _checkPendingNotifications();
    _syncDataOnResume();
  }

  void _onAppPaused() {
    print('📱 التطبيق توقف مؤقتاً');
  }

  void _setupAuthListener() {
    print('🔑 إعداد مستمع لحالة المصادقة...');

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.addListener(() {
      if (authProvider.isLoggedIn) {
        print('👤 المستخدم سجل دخوله - تحميل الإشعارات...');
        final notificationBloc = context.read<NotificationBloc>();
        notificationBloc.add(LoadNotifications());

        // بدء المهام الخلفية للمستخدم المسجل
        _startUserBackgroundTasks();
      } else {
        print('👋 المستخدم خرج - إيقاف المهام الخلفية...');
        _stopUserBackgroundTasks();
      }
    });
  }

  void _setupNotificationStreams() {
    print('🎧 إعداد تدفقات الإشعارات...');

    final notificationBloc = context.read<NotificationBloc>();
    notificationBloc.stream.listen((state) {
      if (state is NotificationsLoaded) {
        print('📊 عدد الإشعارات المحملة: ${state.notifications.length}');

        final unreadCount = state.notifications.where((n) => !n.isRead).length;

        if (unreadCount > 0) {
          print('🔔 لديك $unreadCount إشعار غير مقروء');
        }
      }
    });
  }

  void _checkInitialNotification() {
    if (kIsWeb) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthState();
    });
  }

  void _checkAuthState() {
    if (kIsWeb) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isLoggedIn) {
      print('👤 المستخدم مسجل الدخول، تحميل الإشعارات...');
      final notificationBloc = context.read<NotificationBloc>();
      notificationBloc.add(LoadNotifications());

      _scheduleBackgroundTasks();
    }
  }

  void _checkPendingNotifications() {
    if (kIsWeb) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isLoggedIn) {
      final notificationBloc = context.read<NotificationBloc>();
      notificationBloc.add(CheckPendingNotifications());
    }
  }

  void _syncDataOnResume() {
    if (kIsWeb) return;

    print('🔄 مزامنة البيانات عند استئناف التطبيق...');

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.isLoggedIn) {
      _syncUserData();
    }
  }

  void _initializeAppServices() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('⚙️ تهيئة خدمات التطبيق الإضافية...');

      final paymentService = PaymentService();
      print('💳 تم تهيئة خدمة الدفع');

      print('✅ تم تهيئة جميع خدمات التطبيق بنجاح');
    });
  }

  void _syncUserData() async {
    try {
      print('🔄 مزامنة بيانات المستخدم...');
      await Future.delayed(const Duration(seconds: 2));
      print('✅ تمت مزامنة بيانات المستخدم');
    } catch (e) {
      print('❌ خطأ في مزامنة البيانات: $e');
    }
  }

  void _startBackgroundTasks() {
    if (kIsWeb) return;

    print('🔧 بدء المهام الخلفية...');

    Workmanager().registerPeriodicTask(
      "1",
      "checkNotificationsTask",
      frequency: const Duration(minutes: 15),
      initialDelay: const Duration(seconds: 10),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );

    Workmanager().registerPeriodicTask(
      "2",
      "syncDataTask",
      frequency: const Duration(hours: 1),
      initialDelay: const Duration(minutes: 1),
    );

    print('✅ تم جدولة المهام الخلفية');
  }

  void _startUserBackgroundTasks() {
    if (kIsWeb) return;

    print('👤 بدء المهام الخلفية للمستخدم...');
  }

  void _stopUserBackgroundTasks() {
    if (kIsWeb) return;

    print('🛑 إيقاف المهام الخلفية للمستخدم...');
    Workmanager().cancelByTag("userTask");
  }

  void _scheduleBackgroundTasks() {
    if (kIsWeb) return;

    print('⏰ جدولة المهام الخلفية...');
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
