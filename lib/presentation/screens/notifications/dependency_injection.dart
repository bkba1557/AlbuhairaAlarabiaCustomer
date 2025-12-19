// // bloc/notification/dependency_injection.dart
// import 'package:customer/bloc/notification_bloc.dart';
// import 'package:customer/data/repositories/notification_repository.dart';
// import 'package:get_it/get_it.dart';

// void setupNotificationDependencies() {
//   final getIt = GetIt.instance;
  
//   // التسجيل كـ Singleton
//   getIt.registerLazySingleton<NotificationRepository>(
//     () => NotificationRepository(),
//   );

//   getIt.registerFactory<NotificationBloc>(
//     () => NotificationBloc(
//       notificationRepository: getIt<NotificationRepository>(),
//     ),
//   );
// }