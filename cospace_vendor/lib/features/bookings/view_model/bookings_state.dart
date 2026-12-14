import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';

sealed class BookingsState extends Equatable {
  const BookingsState();

  @override
  List<Object?> get props => [];
}

final class BookingsInitial extends BookingsState {
  const BookingsInitial();
}

final class BookingsLoading extends BookingsState {
  const BookingsLoading();
}

final class BookingsLoaded extends BookingsState {
  final List<ReservationModel> allBookings;
  final List<ReservationModel> filteredBookings;
  final String? selectedVenueId;

  const BookingsLoaded({
    required this.allBookings,
    required this.filteredBookings,
    this.selectedVenueId,
  });

  @override
  List<Object?> get props => [allBookings, filteredBookings, selectedVenueId];
}

final class BookingsError extends BookingsState {
  final String message;

  const BookingsError(this.message);

  @override
  List<Object?> get props => [message];
}
