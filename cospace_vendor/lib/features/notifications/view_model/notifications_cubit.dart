import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/services/notification_service.dart';
import 'package:cospace_vendor/core/storage/cache_helper.dart';
import 'package:cospace_vendor/core/storage/local_keys.dart';
import 'package:cospace_vendor/features/notifications/model/notifications_repository.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_state.dart';

/// Cubit listening to real-time booking notifications and triggering local notifications.
class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository _repository;
  final NotificationService _notificationService;
  StreamSubscription? _notificationsSubscription;
  final Set<String> _knownNotificationIds = {};
  bool _isFirstLoad = true;
  int _incomingAlertCounter = 0;

  NotificationsCubit({
    NotificationsRepository? repository,
    NotificationService? notificationService,
  })  : _repository = repository ?? NotificationsRepository(),
        _notificationService =
            notificationService ?? NotificationService.instance,
        super(const NotificationsInitial());

  /// Listens to incoming real-time notifications from Customer App bookings.
  void listenToNotifications() {
    if (!isClosed) emit(const NotificationsLoading());
    _notificationsSubscription?.cancel();
    _notificationsSubscription =
        _repository.getNotificationsStream().listen(
      (notifications) {
        if (isClosed) return;
        final unreadCount = notifications.where((n) => !n.isRead).length;

        VendorNotificationModel? latestIncoming;
        if (!_isFirstLoad) {
          final newUnread = notifications
              .where((n) => !_knownNotificationIds.contains(n.id) && !n.isRead)
              .toList();
          for (final n in newUnread) {
            _triggerLocalNotification(n);
          }
          if (newUnread.isNotEmpty) {
            latestIncoming = newUnread.first;
            _incomingAlertCounter++;
          }
        }

        _knownNotificationIds
          ..clear()
          ..addAll(notifications.map((n) => n.id));
        _isFirstLoad = false;

        emit(NotificationsLoaded(
          notifications: notifications,
          unreadCount: unreadCount,
          latestIncoming: latestIncoming,
          incomingAlertId: _incomingAlertCounter,
        ));
      },
      onError: (error) {
        if (isClosed) return;
        emit(NotificationsError(error.toString()));
      },
    );
  }

  String _currentLanguageCode() {
    try {
      return CacheHelper.getString(AppLocalKeys.languageCode) ?? 'ar';
    } catch (_) {
      return 'ar';
    }
  }

  void _triggerLocalNotification(VendorNotificationModel item) {
    final lang = _currentLanguageCode();
    _notificationService
        .showBookingNotification(
          title: item.localizedTitleForLanguage(lang),
          body: item.localizedMessageForLanguage(lang),
          notificationId: item.id.hashCode & 0x7fffffff,
        )
        .catchError((_) {});
  }

  /// Sends a test notification without triggering duplicate local banners.
  Future<void> sendTestNotification({
    String venueName = 'Downtown CoSpace',
    String customerName = 'Ahmed Ali',
    int roomNumber = 1,
  }) async {
    String? createdId;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    try {
      createdId = await _repository.createNotification(
        venueId: 'test_venue_id',
        venueName: venueName,
        customerName: customerName,
        roomNumber: roomNumber,
        reservationDate: today,
        timeSlot: '11:00',
      );
    } catch (_) {}

    // If offline/local or stream hasn't completed initial load yet, show directly
    // and mark ID known so the stream listener won't fire a duplicate banner.
    if (createdId == null || createdId == 'local_notif' || _isFirstLoad) {
      if (createdId != null && createdId != 'local_notif') {
        _knownNotificationIds.add(createdId);
      }
      final lang = _currentLanguageCode();
      final model = VendorNotificationModel(
        id: createdId ?? 'local_test',
        venueId: 'test_venue_id',
        venueName: venueName,
        customerName: customerName,
        roomNumber: roomNumber,
        reservationDate: today,
        timeSlot: '11:00',
        createdAt: DateTime.now(),
        isRead: false,
        type: 'booking_created',
      );
      await _notificationService.showBookingNotification(
        title: model.localizedTitleForLanguage(lang),
        body: model.localizedMessageForLanguage(lang),
        notificationId:
            createdId != null ? (createdId.hashCode & 0x7fffffff) : null,
      );

      final current = state;
      if (kIsWeb && !isClosed && current is NotificationsLoaded) {
        _incomingAlertCounter++;
        emit(NotificationsLoaded(
          notifications: current.notifications,
          unreadCount: current.unreadCount,
          latestIncoming: model,
          incomingAlertId: _incomingAlertCounter,
        ));
      }
    }
  }

  /// Marks a specific notification as read.
  Future<void> markAsRead(String id) async {
    try {
      await _repository.markAsRead(id);
    } catch (_) {}
  }

  /// Marks all notifications as read.
  Future<void> markAllAsRead() async {
    try {
      await _repository.markAllAsRead();
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _notificationsSubscription?.cancel();
    return super.close();
  }
}
