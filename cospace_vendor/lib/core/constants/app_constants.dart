abstract final class AppConstants {
  static const int maxSeatsPerRoom = 6;

  static const int minSeatsPerRoom = 1;

  static const int minRoomsCount = 1;

  static const List<String> dailyFixedTimeSlots = [
    '09:00',
    '11:00',
    '13:00',
    '15:00',
    '17:00',
  ];

  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';
  static const String venuesCollection = 'venues';
  static const String bookingsCollection = 'bookings';
  static const String reservationsCollection = 'bookings';
  static const String vendorNotificationsCollection = 'vendor_notifications';
}
