/// Domain-level constants shared across the Vendor App.
abstract final class AppConstants {
  /// Maximum number of seats per room (Vendor business rule: max 6 seats).
  static const int maxSeatsPerRoom = 6;

  /// Minimum number of seats per room.
  static const int minSeatsPerRoom = 1;

  /// Minimum number of rooms for a venue.
  static const int minRoomsCount = 1;

  /// The five fixed daily time slots available for booking.
  static const List<String> dailyFixedTimeSlots = [
    '09:00',
    '11:00',
    '13:00',
    '15:00',
    '17:00',
  ];

  // ── Firestore Collections ──
  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';
  static const String venuesCollection = 'venues';
  static const String bookingsCollection = 'bookings';
  static const String reservationsCollection = 'bookings';
  static const String vendorNotificationsCollection = 'vendor_notifications';
}
