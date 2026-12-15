import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/features/bookings/model/bookings_repository.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';
import 'package:cospace_vendor/features/bookings/view_model/bookings_state.dart';

class BookingsCubit extends Cubit<BookingsState> {
  final BookingsRepository _repository;
  StreamSubscription? _bookingsSubscription;
  List<ReservationModel> _cachedBookings = [];
  String? _currentVenueFilter;

  BookingsCubit({BookingsRepository? repository})
      : _repository = repository ?? BookingsRepository(),
        super(const BookingsInitial());

  void listenToBookings() {
    emit(const BookingsLoading());
    _bookingsSubscription?.cancel();
    _bookingsSubscription = _repository.getBookingsStream().listen(
      (bookings) {
        _cachedBookings = bookings;
        _applyFilterAndEmit();
      },
      onError: (error) {
        emit(BookingsError(error.toString()));
      },
    );
  }

  void filterByVenue(String? venueId) {
    _currentVenueFilter = venueId;
    _applyFilterAndEmit();
  }

  void _applyFilterAndEmit() {
    List<ReservationModel> filtered = _cachedBookings;
    if (_currentVenueFilter != null && _currentVenueFilter!.isNotEmpty) {
      filtered = _cachedBookings
          .where((b) => b.venueId == _currentVenueFilter)
          .toList();
    }
    emit(BookingsLoaded(
      allBookings: _cachedBookings,
      filteredBookings: filtered,
      selectedVenueId: _currentVenueFilter,
    ));
  }

  @override
  Future<void> close() {
    _bookingsSubscription?.cancel();
    return super.close();
  }
}
