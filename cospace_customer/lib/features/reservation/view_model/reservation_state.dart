import 'package:equatable/equatable.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';
import 'package:cospace_customer/core/utils/extensions/date_extensions.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';

/// One-shot result of a booking attempt, shown by the screen listener.
enum BookingNotice {
  success,
  slotTaken,
  incomplete,
  invalidSeats,
  invalidSlot,
  loginRequired,
  failed,
}

/// Reservation screen states.
abstract class ReservationState extends Equatable {
  const ReservationState();

  @override
  List<Object?> get props => [];
}

class ReservationInitial extends ReservationState {
  const ReservationInitial();
}

class ReservationSlotsLoaded extends ReservationState {
  final String venueId;
  final List<BookingModel> bookings;
  final int? selectedRoomNumber;
  final int seatsCount;
  final int maxSeats;
  final String? selectedDate;
  final String? selectedTimeSlot;
  final bool isSubmitting;
  final BookingNotice? notice;
  final int noticeId;

  const ReservationSlotsLoaded({
    required this.venueId,
    required this.bookings,
    this.selectedRoomNumber,
    this.seatsCount = 1,
    this.maxSeats = AppConstants.maxSeatsPerRoom,
    this.selectedDate,
    this.selectedTimeSlot,
    this.isSubmitting = false,
    this.notice,
    this.noticeId = 0,
  });

  @override
  List<Object?> get props => [
        venueId,
        bookings,
        selectedRoomNumber,
        seatsCount,
        maxSeats,
        selectedDate,
        selectedTimeSlot,
        isSubmitting,
        notice,
        noticeId,
      ];

  ReservationSlotsLoaded copyWith({
    List<BookingModel>? bookings,
    int? selectedRoomNumber,
    int? seatsCount,
    int? maxSeats,
    String? selectedDate,
    String? selectedTimeSlot,
    bool clearTimeSlot = false,
    bool? isSubmitting,
    BookingNotice? notice,
    bool clearNotice = false,
    int? noticeId,
  }) {
    return ReservationSlotsLoaded(
      venueId: venueId,
      bookings: bookings ?? this.bookings,
      selectedRoomNumber: selectedRoomNumber ?? this.selectedRoomNumber,
      seatsCount: seatsCount ?? this.seatsCount,
      maxSeats: maxSeats ?? this.maxSeats,
      selectedDate: selectedDate ?? this.selectedDate,
      selectedTimeSlot:
          clearTimeSlot ? null : (selectedTimeSlot ?? this.selectedTimeSlot),
      isSubmitting: isSubmitting ?? this.isSubmitting,
      notice: clearNotice ? null : (notice ?? this.notice),
      noticeId: noticeId ?? this.noticeId,
    );
  }

  /// A slot is taken when this room is already booked on the selected date and not cancelled.
  bool isSlotBooked(int roomNumber, String timeSlot) {
    final date = selectedDate;
    if (date == null) return false;
    return bookings.any(
      (booking) =>
          booking.roomNumber == roomNumber &&
          booking.date == date &&
          booking.timeSlot == timeSlot &&
          !booking.isCancelled,
    );
  }

  /// Whether [timeSlot] on [selectedDate] is already in the past.
  bool isSlotPast(String timeSlot, {DateTime? now}) {
    final date = selectedDate;
    if (date == null) return false;
    return isTimeSlotInPast(date, timeSlot, now: now);
  }

  /// Number of unreserved, upcoming time slots remaining for [roomNumber] on [selectedDate].
  int availableSlotsCount(int roomNumber, {DateTime? now}) {
    return AppConstants.dailyFixedTimeSlots
        .where(
          (slot) =>
              !isSlotBooked(roomNumber, slot) && !isSlotPast(slot, now: now),
        )
        .length;
  }

  /// Whether all remaining upcoming slots for [roomNumber] on [selectedDate] are booked.
  bool isRoomFullyBooked(int roomNumber, {DateTime? now}) {
    final upcoming = AppConstants.dailyFixedTimeSlots
        .where((slot) => !isSlotPast(slot, now: now))
        .toList();
    if (upcoming.isEmpty) return false;
    return upcoming.every((slot) => isSlotBooked(roomNumber, slot));
  }
}
