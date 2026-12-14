import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cospace_vendor/core/services/firebase_service.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';

/// Repository managing real-time notifications dispatched by Customer App.
class NotificationsRepository {
  final FirebaseService _firebaseService;

  NotificationsRepository({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService.instance;

  /// Stream of booking notifications with in-memory descending sorting.
  Stream<List<VendorNotificationModel>> getNotificationsStream() {
    if (!_firebaseService.isInitialized) {
      return Stream.value(const []);
    }

    return _firebaseService.vendorNotificationsRef.snapshots().map((snapshot) {
      final list = snapshot.docs.map((doc) {
        return VendorNotificationModel.fromJson(doc.data(), doc.id);
      }).toList();

      list.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });

      return list;
    });
  }

  /// Creates a notification document (useful for testing and simulated bookings).
  Future<String> createNotification({
    required String venueId,
    required String venueName,
    required String customerName,
    required int roomNumber,
    required String reservationDate,
    required String timeSlot,
  }) async {
    if (!_firebaseService.isInitialized) return 'local_notif';

    final docRef = await _firebaseService.vendorNotificationsRef.add({
      'venueId': venueId,
      'venueName': venueName,
      'customerName': customerName,
      'roomNumber': roomNumber,
      'reservationDate': reservationDate,
      'timeSlot': timeSlot,
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });
    return docRef.id;
  }

  /// Marks a notification as read.
  Future<void> markAsRead(String notificationId) async {
    if (!_firebaseService.isInitialized) return;
    try {
      await _firebaseService.vendorNotificationsRef
          .doc(notificationId)
          .update({'isRead': true});
    } catch (_) {}
  }

  /// Marks all unread notifications as read in batches of up to 450 writes.
  Future<void> markAllAsRead() async {
    if (!_firebaseService.isInitialized) return;
    try {
      final unreadSnap = await _firebaseService.vendorNotificationsRef
          .where('isRead', isEqualTo: false)
          .get();
      if (unreadSnap.docs.isEmpty) return;

      const chunkSize = 450;
      for (var i = 0; i < unreadSnap.docs.length; i += chunkSize) {
        final end = (i + chunkSize < unreadSnap.docs.length)
            ? i + chunkSize
            : unreadSnap.docs.length;
        final batch = _firebaseService.firestore.batch();
        for (var j = i; j < end; j++) {
          batch.update(unreadSnap.docs[j].reference, {'isRead': true});
        }
        await batch.commit();
      }
    } catch (_) {}
  }
}
