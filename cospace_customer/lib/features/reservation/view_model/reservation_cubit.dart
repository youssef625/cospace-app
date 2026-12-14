import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';
import 'package:cospace_customer/core/services/vendor_notification_dispatcher.dart';
import 'package:cospace_customer/core/utils/extensions/date_extensions.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/model/reservation_repository.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_state.dart';

/// Cubit for room selection and real-time slot booking.
class ReservationCubit extends Cubit<ReservationState> {
  ReservationCubit({
    ReservationRepository? reservationRepository,
    VendorNotificationDispatcher? notificationDispatcher,
    DateTime Function()? nowProvider,
  })  : _repository = reservationRepository ?? ReservationRepository(),
        _notificationDispatcher =
            notificationDispatcher ?? VendorNotificationDispatcher.instance,
        _now = nowProvider ?? DateTime.now,
        super(const ReservationInitial());

  final ReservationRepository _repository;
  final VendorNotificationDispatcher _notificationDispatcher;
  final DateTime Function() _now;
  StreamSubscription<List<BookingModel>>? _bookingSubscription;

  /// Starts a booking session and listens to this venue's bookings.
  void startBooking({
    required String venueId,
    int roomsCount = 1,
    int maxSeats = AppConstants.maxSeatsPerRoom,
  }) {
    _bookingSubscription?.cancel();
    if (isClosed) return;
    final clampedMaxSeats = maxSeats.clamp(
      AppConstants.minSeatsPerRoom,
      AppConstants.maxSeatsPerRoom,
    );
    emit(ReservationSlotsLoaded(
      venueId: venueId,
      bookings: const [],
      selectedRoomNumber: roomsCount >= 1 ? 1 : null,
      maxSeats: clampedMaxSeats,
      selectedDate: defaultBookableDate(
        AppConstants.dailyFixedTimeSlots,
        now: _now(),
      ),
    ));

    _bookingSubscription = _repository
        .watchVenueBookings(venueId: venueId)
        .listen(
      (bookings) {
        if (isClosed) return;
        final current = state;
        if (current is ReservationSlotsLoaded && current.venueId == venueId) {
          final updated = current.copyWith(bookings: bookings);
          final room = updated.selectedRoomNumber;
          final slot = updated.selectedTimeSlot;
          final slotTakenLive =
              room != null && slot != null && updated.isSlotBooked(room, slot);
          emit(slotTakenLive ? updated.copyWith(clearTimeSlot: true) : updated);
        }
      },
      onError: (_) {
        if (!isClosed) _notify(BookingNotice.failed);
      },
    );
  }

  void stopWatching() {
    _bookingSubscription?.cancel();
    _bookingSubscription = null;
  }

  void selectRoomNumber(int roomNumber) {
    final current = state;
    if (current is! ReservationSlotsLoaded || isClosed) return;
    emit(current.copyWith(
      selectedRoomNumber: roomNumber,
      clearTimeSlot: true,
    ));
  }

  void incrementGuestSeats() {
    final current = state;
    if (current is! ReservationSlotsLoaded || isClosed) return;
    if (current.seatsCount >= current.maxSeats) return;
    emit(current.copyWith(seatsCount: current.seatsCount + 1));
  }

  void decrementGuestSeats() {
    final current = state;
    if (current is! ReservationSlotsLoaded || isClosed) return;
    if (current.seatsCount <= AppConstants.minSeatsPerRoom) return;
    emit(current.copyWith(seatsCount: current.seatsCount - 1));
  }

  void selectDate(String date) {
    final current = state;
    if (current is! ReservationSlotsLoaded || isClosed) return;
    emit(current.copyWith(selectedDate: date, clearTimeSlot: true));
  }

  void selectTimeSlot(String timeSlot) {
    final current = state;
    if (current is! ReservationSlotsLoaded || isClosed) return;
    if (!AppConstants.dailyFixedTimeSlots.contains(timeSlot)) return;
    final roomNumber = current.selectedRoomNumber;
    if (roomNumber == null) return;
    if (current.isSlotBooked(roomNumber, timeSlot) ||
        current.isSlotPast(timeSlot, now: _now())) {
      return;
    }
    emit(current.copyWith(selectedTimeSlot: timeSlot));
  }

  Future<void> confirmRealtimeBooking({
    required String venueId,
    required String venueName,
    required String customerId,
    String? customerName,
  }) async {
    final current = state;
    if (current is! ReservationSlotsLoaded || current.isSubmitting || isClosed) {
      return;
    }

    if (customerId.isEmpty) {
      _notify(BookingNotice.loginRequired);
      return;
    }
    if (current.selectedRoomNumber == null ||
        current.selectedDate == null ||
        current.selectedTimeSlot == null) {
      _notify(BookingNotice.incomplete);
      return;
    }
    if (current.seatsCount < AppConstants.minSeatsPerRoom ||
        current.seatsCount > current.maxSeats) {
      _notify(BookingNotice.invalidSeats);
      return;
    }
    if (!AppConstants.dailyFixedTimeSlots.contains(current.selectedTimeSlot) ||
        current.isSlotPast(current.selectedTimeSlot!, now: _now())) {
      _notify(BookingNotice.invalidSlot, clearTimeSlot: true);
      return;
    }
    if (current.isSlotBooked(
      current.selectedRoomNumber!,
      current.selectedTimeSlot!,
    )) {
      _notify(BookingNotice.slotTaken);
      return;
    }

    emit(current.copyWith(isSubmitting: true, clearNotice: true));
    try {
      await _repository.bookRoomInRealTime(
        BookingModel(
          id: '',
          venueId: venueId,
          venueName: venueName,
          customerId: customerId,
          customerName: (customerName ?? '').trim(),
          roomNumber: current.selectedRoomNumber!,
          seatsCount: current.seatsCount,
          date: current.selectedDate!,
          timeSlot: current.selectedTimeSlot!,
        ),
      );

      // Dispatch booking notification to vendor app in real-time
      await _notificationDispatcher.dispatchBookingNotification(
        venueId: venueId,
        venueName: venueName,
        customerName: customerName ?? customerId,
        roomNumber: current.selectedRoomNumber!,
        reservationDate: current.selectedDate!,
        timeSlot: current.selectedTimeSlot!,
      );

      _notify(BookingNotice.success, isSubmitting: false);
    } on SlotAlreadyBookedException {
      _notify(BookingNotice.slotTaken, isSubmitting: false, clearTimeSlot: true);
    } catch (_) {
      _notify(BookingNotice.failed, isSubmitting: false);
    }
  }

  void _notify(
    BookingNotice notice, {
    bool isSubmitting = false,
    bool clearTimeSlot = false,
  }) {
    if (isClosed) return;
    final current = state;
    if (current is! ReservationSlotsLoaded) return;
    emit(current.copyWith(
      notice: notice,
      noticeId: current.noticeId + 1,
      isSubmitting: isSubmitting,
      clearTimeSlot: clearTimeSlot,
    ));
  }

  @override
  Future<void> close() {
    _bookingSubscription?.cancel();
    return super.close();
  }
}
