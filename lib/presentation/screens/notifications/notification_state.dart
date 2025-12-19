
import 'package:customer/data/models/notification_model.dart';
import 'package:equatable/equatable.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<AppNotification> notifications;
  final int currentPage;
  final bool hasReachedMax;
  final Map<String, dynamic>? stats;

  const NotificationLoaded({
    required this.notifications,
    required this.currentPage,
    required this.hasReachedMax,
    this.stats,
  });

  NotificationLoaded copyWith({
    List<AppNotification>? notifications,
    int? currentPage,
    bool? hasReachedMax,
    Map<String, dynamic>? stats,
  }) {
    return NotificationLoaded(
      notifications: notifications ?? this.notifications,
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      stats: stats ?? this.stats,
    );
  }

  @override
  List<Object> get props => [notifications, currentPage, hasReachedMax];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError({required this.message});

  @override
  List<Object> get props => [message];
}