import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:cospace_customer/core/services/firebase_service.dart';

/// Dispatches a notification event to the Vendor app upon successful booking.
class VendorNotificationDispatcher {
  VendorNotificationDispatcher._();
  static final VendorNotificationDispatcher instance =
      VendorNotificationDispatcher._();

  /// Writes a notification document that the Vendor app listens to.
  Future<void> dispatchBookingNotification({
    required String venueId,
    required String venueName,
    required String customerName,
    required int roomNumber,
    required String reservationDate,
    required String timeSlot,
  }) async {
    if (!FirebaseService.instance.isInitialized) return;

    try {
      await FirebaseService.instance.vendorNotificationsRef.add({
        'type': 'booking_created',
        'title': 'حجز جديد',
        'message': '$customerName قام بحجز غرفة رقم #$roomNumber في $venueName',
        'venueId': venueId,
        'venueName': venueName,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'reservationDate': reservationDate,
        'timeSlot': timeSlot,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } catch (error) {
      debugPrint('Failed to dispatch vendor booking notification: $error');
    }
  }

  /// Dispatches notification when customer cancels a booking.
  Future<void> dispatchCancellationNotification({
    required String venueId,
    required String venueName,
    required String customerName,
    required int roomNumber,
    required String reservationDate,
    required String timeSlot,
  }) async {
    if (!FirebaseService.instance.isInitialized) return;

    try {
      await FirebaseService.instance.vendorNotificationsRef.add({
        'type': 'booking_cancelled',
        'title': 'إلغاء حجز',
        'message':
            'قام $customerName بإلغاء حجز غرفة رقم #$roomNumber في $venueName يوم $reservationDate الساعة $timeSlot',
        'venueId': venueId,
        'venueName': venueName,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'reservationDate': reservationDate,
        'timeSlot': timeSlot,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } catch (error) {
      debugPrint('Failed to dispatch vendor cancellation notification: $error');
    }
  }

  /// Dispatches notification when customer reschedules a booking.
  Future<void> dispatchRescheduleNotification({
    required String venueId,
    required String venueName,
    required String customerName,
    required int roomNumber,
    required String oldDate,
    required String newDate,
    required String oldTimeSlot,
    required String newTimeSlot,
  }) async {
    if (!FirebaseService.instance.isInitialized) return;

    try {
      await FirebaseService.instance.vendorNotificationsRef.add({
        'type': 'booking_rescheduled',
        'title': 'تعديل موعد الحجز',
        'message':
            'قام $customerName بنقل حجز غرفة رقم #$roomNumber إلى $newDate الساعة $newTimeSlot (الموعد السابق: $oldDate $oldTimeSlot)',
        'venueId': venueId,
        'venueName': venueName,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'reservationDate': newDate,
        'timeSlot': newTimeSlot,
        'oldDate': oldDate,
        'oldTimeSlot': oldTimeSlot,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } catch (error) {
      debugPrint('Failed to dispatch vendor reschedule notification: $error');
    }
  }

  /// Dispatches notification when customer updates seats count.
  Future<void> dispatchSeatsUpdateNotification({
    required String venueId,
    required String venueName,
    required String customerName,
    required int roomNumber,
    required int oldSeats,
    required int newSeats,
    required String reservationDate,
    required String timeSlot,
  }) async {
    if (!FirebaseService.instance.isInitialized) return;

    try {
      await FirebaseService.instance.vendorNotificationsRef.add({
        'type': 'booking_seats_updated',
        'title': 'تعديل مقاعد الحجز',
        'message':
            'قام $customerName بتعديل عدد مقاعد غرفة رقم #$roomNumber في $venueName من $oldSeats إلى $newSeats مقاعد',
        'venueId': venueId,
        'venueName': venueName,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'reservationDate': reservationDate,
        'timeSlot': timeSlot,
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    } catch (error) {
      debugPrint('Failed to dispatch vendor seats update notification: $error');
    }
  }
}
