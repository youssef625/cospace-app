import 'package:cospace_vendor/core/services/firebase_service.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';

/// Repository managing room reservations in Firestore.
class BookingsRepository {
  final FirebaseService _firebaseService;
  final Map<String, String> _customerNameCache = {};

  BookingsRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  List<ReservationModel> _sortReservations(List<ReservationModel> list) {
    list.sort((a, b) {
      final dateCmp = b.reservationDate.compareTo(a.reservationDate);
      if (dateCmp != 0) return dateCmp;
      return b.timeSlot.compareTo(a.timeSlot);
    });
    return list;
  }

  Future<List<ReservationModel>> _enrichCustomerNames(
    List<ReservationModel> list,
  ) async {
    if (!_firebaseService.isInitialized || list.isEmpty) return list;

    final missingUids = list
        .where(
          (r) =>
              r.customerName.trim().isEmpty &&
              r.customerId.trim().isNotEmpty &&
              !_customerNameCache.containsKey(r.customerId),
        )
        .map((r) => r.customerId)
        .toSet();

    if (missingUids.isNotEmpty) {
      await Future.wait(
        missingUids.map((uid) async {
          try {
            final doc = await _firebaseService.usersRef.doc(uid).get();
            final data = doc.data();
            final fullName = (data?['fullName'] as String? ?? '').trim();
            final email = (data?['email'] as String? ?? '').trim();
            _customerNameCache[uid] = fullName.isNotEmpty ? fullName : email;
          } catch (_) {
            _customerNameCache[uid] = '';
          }
        }),
      );
    }

    return list.map((r) {
      if (r.customerName.trim().isNotEmpty) return r;
      final resolved = _customerNameCache[r.customerId] ?? '';
      return resolved.isNotEmpty ? r.copyWith(customerName: resolved) : r;
    }).toList();
  }

  /// Real-time stream of all reservations, sorted descending by date & slot.
  Stream<List<ReservationModel>> getBookingsStream() {
    if (!_firebaseService.isInitialized) {
      return Stream.value(const []);
    }

    return _firebaseService.reservationsRef.snapshots().asyncMap((snapshot) {
      final list = snapshot.docs.map((doc) {
        return ReservationModel.fromJson(doc.data(), doc.id);
      }).toList();
      return _enrichCustomerNames(_sortReservations(list));
    });
  }

  /// Real-time stream of reservations filtered by a specific venue.
  Stream<List<ReservationModel>> getBookingsByVenueStream(String venueId) {
    if (!_firebaseService.isInitialized) {
      return Stream.value(const []);
    }

    return _firebaseService.reservationsRef
        .where('venueId', isEqualTo: venueId)
        .snapshots()
        .asyncMap((snapshot) {
      final list = snapshot.docs.map((doc) {
        return ReservationModel.fromJson(doc.data(), doc.id);
      }).toList();
      return _enrichCustomerNames(_sortReservations(list));
    });
  }
}
