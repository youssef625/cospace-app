import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_customer/core/services/vendor_notification_dispatcher.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/model/reservation_repository.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_state.dart';

/// Cubit managing a customer's personal bookings, cancellation, and updates.
class CustomerBookingsCubit extends Cubit<CustomerBookingsState> {
  final ReservationRepository _repository;
  final VendorNotificationDispatcher _notificationDispatcher;
  StreamSubscription<List<BookingModel>>? _subscription;
  int _noticeCounter = 0;

  CustomerBookingsCubit({
    ReservationRepository? repository,
    VendorNotificationDispatcher? notificationDispatcher,
  })  : _repository = repository ?? ReservationRepository(),
        _notificationDispatcher =
            notificationDispatcher ?? VendorNotificationDispatcher.instance,
        super(const CustomerBookingsState());

  String _resolveCustomerName(BookingModel booking, String? customerName) {
    final trimmed = customerName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) return trimmed;
    return booking.customerId;
  }

  /// Starts listening to real-time bookings for the logged-in customer.
  void watchBookings(String customerId) {
    if (customerId.isEmpty) {
      if (!isClosed) {
        emit(state.copyWith(
          isLoading: false,
          hasLoadError: false,
          bookings: const [],
          clearNotice: true,
        ));
      }
      return;
    }
    _subscription?.cancel();
    if (!isClosed) {
      emit(state.copyWith(
        isLoading: true,
        hasLoadError: false,
        clearNotice: true,
      ));
    }
    _subscription =
        _repository.watchCustomerBookings(customerId: customerId).listen(
      (bookings) {
        if (isClosed) return;
        emit(state.copyWith(
          bookings: bookings,
          isLoading: false,
          hasLoadError: false,
          clearNotice: true,
        ));
      },
      onError: (_) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoading: false,
          hasLoadError: true,
          clearNotice: true,
        ));
      },
    );
  }

  /// Cancels booking via Partial Update and notifies vendor.
  Future<bool> cancelBooking(
    BookingModel booking, {
    String? customerName,
  }) async {
    if (!isClosed) {
      emit(state.copyWith(
        actionStatus: BookingActionStatus.loading,
        clearNotice: true,
      ));
    }
    try {
      await _repository.cancelBooking(booking.id);

      await _notificationDispatcher.dispatchCancellationNotification(
        venueId: booking.venueId,
        venueName: booking.venueName,
        customerName: _resolveCustomerName(booking, customerName),
        roomNumber: booking.roomNumber,
        reservationDate: booking.date,
        timeSlot: booking.timeSlot,
      );

      if (!isClosed) {
        final updatedBookings = state.bookings
            .map((b) => b.id == booking.id ? b.copyWith(status: 'cancelled') : b)
            .toList();
        emit(state.copyWith(
          bookings: updatedBookings,
          actionStatus: BookingActionStatus.success,
          notice: CustomerBookingNotice.cancelledSuccess,
          noticeId: ++_noticeCounter,
        ));
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          actionStatus: BookingActionStatus.failure,
          notice: CustomerBookingNotice.cancelFailed,
          noticeId: ++_noticeCounter,
        ));
      }
      return false;
    }
  }

  /// Updates seats count via Partial Update and notifies vendor.
  Future<bool> updateSeatsCount({
    required BookingModel booking,
    required int newSeats,
    String? customerName,
  }) async {
    if (!isClosed) {
      emit(state.copyWith(
        actionStatus: BookingActionStatus.loading,
        clearNotice: true,
      ));
    }
    try {
      await _repository.updateBookingSeats(
        bookingId: booking.id,
        newSeatsCount: newSeats,
      );

      await _notificationDispatcher.dispatchSeatsUpdateNotification(
        venueId: booking.venueId,
        venueName: booking.venueName,
        customerName: _resolveCustomerName(booking, customerName),
        roomNumber: booking.roomNumber,
        oldSeats: booking.seatsCount,
        newSeats: newSeats,
        reservationDate: booking.date,
        timeSlot: booking.timeSlot,
      );

      if (!isClosed) {
        final updatedBookings = state.bookings
            .map((b) =>
                b.id == booking.id ? b.copyWith(seatsCount: newSeats) : b)
            .toList();
        emit(state.copyWith(
          bookings: updatedBookings,
          actionStatus: BookingActionStatus.success,
          notice: CustomerBookingNotice.seatsUpdatedSuccess,
          noticeId: ++_noticeCounter,
        ));
      }
      return true;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          actionStatus: BookingActionStatus.failure,
          notice: CustomerBookingNotice.seatsUpdateFailed,
          noticeId: ++_noticeCounter,
        ));
      }
      return false;
    }
  }

  /// Reschedules booking to new date & slot atomically and notifies vendor.
  Future<bool> reschedule({
    required BookingModel oldBooking,
    required String newDate,
    required String newTimeSlot,
    int? newSeats,
    String? customerName,
  }) async {
    if (!isClosed) {
      emit(state.copyWith(
        actionStatus: BookingActionStatus.loading,
        clearNotice: true,
      ));
    }
    try {
      await _repository.rescheduleBooking(
        oldBooking: oldBooking,
        newDate: newDate,
        newTimeSlot: newTimeSlot,
        newSeatsCount: newSeats,
      );

      await _notificationDispatcher.dispatchRescheduleNotification(
        venueId: oldBooking.venueId,
        venueName: oldBooking.venueName,
        customerName: _resolveCustomerName(oldBooking, customerName),
        roomNumber: oldBooking.roomNumber,
        oldDate: oldBooking.date,
        newDate: newDate,
        oldTimeSlot: oldBooking.timeSlot,
        newTimeSlot: newTimeSlot,
      );

      if (!isClosed) {
        final newLockId =
            '${oldBooking.venueId}_room${oldBooking.roomNumber}_${newDate}_$newTimeSlot';
        final updatedBookings = state.bookings
            .map(
              (b) => b.id == oldBooking.id
                  ? b.copyWith(
                      id: newLockId,
                      date: newDate,
                      timeSlot: newTimeSlot,
                      seatsCount: newSeats ?? b.seatsCount,
                    )
                  : b,
            )
            .toList();
        emit(state.copyWith(
          bookings: updatedBookings,
          actionStatus: BookingActionStatus.success,
          notice: CustomerBookingNotice.rescheduledSuccess,
          noticeId: ++_noticeCounter,
        ));
      }
      return true;
    } on SlotAlreadyBookedException {
      if (!isClosed) {
        emit(state.copyWith(
          actionStatus: BookingActionStatus.failure,
          notice: CustomerBookingNotice.slotAlreadyBooked,
          noticeId: ++_noticeCounter,
        ));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(state.copyWith(
          actionStatus: BookingActionStatus.failure,
          notice: CustomerBookingNotice.rescheduleFailed,
          noticeId: ++_noticeCounter,
        ));
      }
      return false;
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
