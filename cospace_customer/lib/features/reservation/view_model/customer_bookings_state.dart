import 'package:equatable/equatable.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';

enum BookingActionStatus { initial, loading, success, failure }

enum CustomerBookingNotice {
  cancelledSuccess,
  cancelFailed,
  seatsUpdatedSuccess,
  seatsUpdateFailed,
  rescheduledSuccess,
  slotAlreadyBooked,
  rescheduleFailed,
}

class CustomerBookingsState extends Equatable {
  final List<BookingModel> bookings;
  final bool isLoading;
  final bool hasLoadError;
  final BookingActionStatus actionStatus;
  final CustomerBookingNotice? notice;
  final int noticeId;

  const CustomerBookingsState({
    this.bookings = const [],
    this.isLoading = true,
    this.hasLoadError = false,
    this.actionStatus = BookingActionStatus.initial,
    this.notice,
    this.noticeId = 0,
  });

  CustomerBookingsState copyWith({
    List<BookingModel>? bookings,
    bool? isLoading,
    bool? hasLoadError,
    BookingActionStatus? actionStatus,
    CustomerBookingNotice? notice,
    int? noticeId,
    bool clearNotice = false,
  }) {
    return CustomerBookingsState(
      bookings: bookings ?? this.bookings,
      isLoading: isLoading ?? this.isLoading,
      hasLoadError: hasLoadError ?? this.hasLoadError,
      actionStatus: actionStatus ?? this.actionStatus,
      notice: clearNotice ? null : (notice ?? this.notice),
      noticeId: noticeId ?? this.noticeId,
    );
  }

  @override
  List<Object?> get props => [
        bookings,
        isLoading,
        hasLoadError,
        actionStatus,
        notice,
        noticeId,
      ];
}
