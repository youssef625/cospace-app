import 'package:cospace_vendor/core/services/firebase_service.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';

/// Repository managing co-working space venues in Firestore.
class VenuesRepository {
  final FirebaseService _firebaseService;

  VenuesRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  /// Real-time stream of all venues.
  Stream<List<VenueModel>> getVenuesStream() {
    if (!_firebaseService.isInitialized) {
      return Stream.value(const []);
    }

    return _firebaseService.venuesRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return VenueModel.fromJson(doc.data(), doc.id);
      }).toList();
    });
  }

  /// Adds a new venue atomically to Firestore.
  Future<String> addVenue(VenueModel venue) async {
    if (!_firebaseService.isInitialized) {
      throw StateError('Firebase is not initialized.');
    }

    final docRef = _firebaseService.venuesRef.doc();
    await docRef.set({...venue.toJson(), 'id': docRef.id});
    return docRef.id;
  }

  /// Partial Update: Updates only the modified fields of a venue.
  /// Does NOT send or overwrite unchanged fields.
  Future<void> updateVenuePartial({
    required String venueId,
    required Map<String, dynamic> updatedFields,
  }) async {
    if (updatedFields.isEmpty) return;
    if (!_firebaseService.isInitialized) {
      throw StateError('Firebase is not initialized.');
    }
    await _firebaseService.venuesRef.doc(venueId).update(updatedFields);
  }

  /// Deletes a venue by its ID.
  Future<void> deleteVenue(String venueId) async {
    if (!_firebaseService.isInitialized) return;
    await _firebaseService.venuesRef.doc(venueId).delete();
  }
}
