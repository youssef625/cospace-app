import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';

sealed class NotificationsState extends Equatable {
  const NotificationsState();

  @override
  List<Object?> get props => [];
}

final class NotificationsInitial extends NotificationsState {
  const NotificationsInitial();
}

final class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

final class NotificationsLoaded extends NotificationsState {
  final List<VendorNotificationModel> notifications;
  final int unreadCount;
  final VendorNotificationModel? latestIncoming;
  final int incomingAlertId;

  const NotificationsLoaded({
    required this.notifications,
    required this.unreadCount,
    this.latestIncoming,
    this.incomingAlertId = 0,
  });

  @override
  List<Object?> get props => [
        notifications,
        unreadCount,
        latestIncoming,
        incomingAlertId,
      ];
}

final class NotificationsError extends NotificationsState {
  final String message;

  const NotificationsError(this.message);

  @override
  List<Object?> get props => [message];
}
