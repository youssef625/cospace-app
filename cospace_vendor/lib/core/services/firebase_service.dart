import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cospace_vendor/core/constants/app_constants.dart';

/// Centralized Firebase references for the Vendor App.
/// All Firestore access goes through this service.
class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  /// Checks if Firebase has been initialized successfully.
  bool get isInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  // ── Collection References ──

  CollectionReference<Map<String, dynamic>> get usersRef =>
      firestore.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get categoriesRef =>
      firestore.collection(AppConstants.categoriesCollection);

  CollectionReference<Map<String, dynamic>> get venuesRef =>
      firestore.collection(AppConstants.venuesCollection);

  CollectionReference<Map<String, dynamic>> get bookingsRef =>
      firestore.collection(AppConstants.bookingsCollection);

  CollectionReference<Map<String, dynamic>> get reservationsRef =>
      firestore.collection(AppConstants.bookingsCollection);

  CollectionReference<Map<String, dynamic>> get vendorNotificationsRef =>
      firestore.collection(AppConstants.vendorNotificationsCollection);
}
