import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/utils/api_exception.dart';
import '../../../data/repositories/notifications_repository.dart';
import '../../../data/models/notification.dart';

/// Notifications State
abstract class NotificationsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class NotificationsInitial extends NotificationsState {}

class NotificationsLoading extends NotificationsState {}

class NotificationsLoaded extends NotificationsState {
  final List<AppNotification> notifications;
  final int unreadCount;

  NotificationsLoaded({
    required this.notifications,
    this.unreadCount = 0,
  });

  @override
  List<Object?> get props => [notifications, unreadCount];
}

class NotificationsError extends NotificationsState {
  final String message;

  NotificationsError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Notifications Cubit
class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _repository = NotificationsRepository();

  NotificationsCubit() : super(NotificationsInitial());

  Future<void> loadNotifications() async {
    emit(NotificationsLoading());
    try {
      final result = await _repository.getNotifications();
      final notifications = result['notifications'] as List<AppNotification>;
      final unreadCount = await _repository.getUnreadCount();

      emit(NotificationsLoaded(
        notifications: notifications,
        unreadCount: unreadCount,
      ));
    } on ApiException catch (e) {
      emit(NotificationsError(message: e.message));
    } catch (e) {
      emit(NotificationsError(message: 'Xato: ${e.toString()}'));
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _repository.markAsRead(id);
      await loadNotifications();
    } on ApiException catch (e) {
      emit(NotificationsError(message: e.message));
    }
  }

  Future<void> loadUnreadCount() async {
    try {
      final count = await _repository.getUnreadCount();
      if (state is NotificationsLoaded) {
        final current = state as NotificationsLoaded;
        emit(NotificationsLoaded(
          notifications: current.notifications,
          unreadCount: count,
        ));
      }
    } catch (e) {
      // Ignore error for unread count
    }
  }
}
