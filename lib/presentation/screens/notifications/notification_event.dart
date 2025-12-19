// // bloc/notification/notification_event.dart
// part of 'notification_bloc.dart';

// abstract class NotificationEvent extends Equatable {
//   const NotificationEvent();

//   @override
//   List<Object> get props => [];
// }

// class LoadNotifications extends NotificationEvent {
//   final int? page;
//   final String? type;
//   final bool? read;

//   const LoadNotifications({this.page, this.type, this.read});

//   @override
//   List<Object> get props => [page ?? 1, type ?? '', read ?? false];
// }

// class LoadMoreNotifications extends NotificationEvent {
//   const LoadMoreNotifications();

//   @override
//   List<Object> get props => [];
// }

// class LoadNotificationStats extends NotificationEvent {
//   const LoadNotificationStats();

//   @override
//   List<Object> get props => [];
// }

// class MarkAsRead extends NotificationEvent {
//   final String notificationId;

//   const MarkAsRead(this.notificationId);

//   @override
//   List<Object> get props => [notificationId];
// }

// class MarkAllAsRead extends NotificationEvent {
//   const MarkAllAsRead();

//   @override
//   List<Object> get props => [];
// }

// class DeleteNotification extends NotificationEvent {
//   final String notificationId;

//   const DeleteNotification(this.notificationId);

//   @override
//   List<Object> get props => [notificationId];
// }

// class RefreshNotifications extends NotificationEvent {
//   const RefreshNotifications();

//   @override
//   List<Object> get props => [];
// }