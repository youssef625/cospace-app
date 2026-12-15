import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';

class FirebaseService {
  FirebaseService._();
  static final FirebaseService instance = FirebaseService._();

  bool get isInitialized {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  FirebaseAuth get auth => FirebaseAuth.instance;
  FirebaseFirestore get firestore => FirebaseFirestore.instance;

  User? get currentUser {
    if (!isInitialized) return null;
    try {
      return auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  bool get isAuthenticated => currentUser != null;

  CollectionReference<Map<String, dynamic>> get usersRef =>
      firestore.collection(AppConstants.usersCollection);

  CollectionReference<Map<String, dynamic>> get categoriesRef =>
      firestore.collection(AppConstants.categoriesCollection);

  CollectionReference<Map<String, dynamic>> get venuesRef =>
      firestore.collection(AppConstants.venuesCollection);

  CollectionReference<Map<String, dynamic>> get bookingsRef =>
      firestore.collection(AppConstants.bookingsCollection);

  CollectionReference<Map<String, dynamic>> get vendorNotificationsRef =>
      firestore.collection(AppConstants.vendorNotificationsCollection);
}
