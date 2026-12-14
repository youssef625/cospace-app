import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cospace_vendor/core/constants/app_constants.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/venues/model/venues_repository.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_state.dart';

/// Cubit managing co-working space venues business logic and state.
class VenuesCubit extends Cubit<VenuesState> {
  final VenuesRepository _repository;
  StreamSubscription? _venuesSubscription;

  VenuesCubit({VenuesRepository? repository})
      : _repository = repository ?? VenuesRepository(),
        super(const VenuesInitial());

  /// Subscribes to real-time venues stream.
  void listenToVenues() {
    if (!isClosed) emit(const VenuesLoading());
    _venuesSubscription?.cancel();
    _venuesSubscription = _repository.getVenuesStream().listen(
      (venues) {
        if (isClosed) return;
        emit(VenuesLoaded(venues));
      },
      onError: (error) {
        if (isClosed) return;
        emit(VenuesError(error.toString()));
      },
    );
  }

  /// Adds a new venue. Rethrows on failure so forms stay open and display errors.
  Future<void> addVenue(VenueModel venue) async {
    await _repository.addVenue(venue);
  }

  /// Partial Update: Compares old vs new values, computes delta (diff),
  /// and sends ONLY modified fields to Firestore.
  Future<void> updateVenue({
    required VenueModel oldVenue,
    String? newName,
    String? newDescription,
    String? newCategoryId,
    String? newImageUrl,
    int? newRoomsCount,
    int? newSeatsPerRoom,
    double? newLat,
    double? newLng,
  }) async {
    final Map<String, dynamic> delta = {};

    if (newName != null &&
        newName.trim().isNotEmpty &&
        newName.trim() != oldVenue.name) {
      delta['name'] = newName.trim();
    }
    if (newDescription != null &&
        newDescription.trim().isNotEmpty &&
        newDescription.trim() != oldVenue.description) {
      delta['description'] = newDescription.trim();
    }
    if (newCategoryId != null &&
        newCategoryId.isNotEmpty &&
        newCategoryId != oldVenue.categoryId) {
      delta['categoryId'] = newCategoryId;
    }
    if (newImageUrl != null &&
        newImageUrl.isNotEmpty &&
        newImageUrl != oldVenue.imageUrl) {
      delta['imageUrl'] = newImageUrl;
    }
    if (newRoomsCount != null &&
        newRoomsCount >= 1 &&
        newRoomsCount != oldVenue.roomsCount) {
      delta['roomsCount'] = newRoomsCount;
    }
    if (newSeatsPerRoom != null &&
        newSeatsPerRoom >= AppConstants.minSeatsPerRoom &&
        newSeatsPerRoom <= AppConstants.maxSeatsPerRoom &&
        newSeatsPerRoom != oldVenue.seatsPerRoom) {
      delta['seatsPerRoom'] = newSeatsPerRoom;
    }
    if (newLat != null && newLat != oldVenue.lat) {
      delta['lat'] = newLat;
    }
    if (newLng != null && newLng != oldVenue.lng) {
      delta['lng'] = newLng;
    }

    if (delta.isEmpty) return;

    await _repository.updateVenuePartial(
      venueId: oldVenue.id,
      updatedFields: delta,
    );
  }

  /// Deletes a venue by ID. Rethrows on failure without clearing loaded state.
  Future<void> deleteVenue(String venueId) async {
    await _repository.deleteVenue(venueId);
  }

  @override
  Future<void> close() {
    _venuesSubscription?.cancel();
    return super.close();
  }
}
