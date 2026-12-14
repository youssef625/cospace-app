// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CoSpace Vendor';

  @override
  String get vendorDashboard => 'Vendor Dashboard';

  @override
  String get venuesTab => 'Venues';

  @override
  String get categoriesTab => 'Categories';

  @override
  String get bookingsTab => 'Bookings';

  @override
  String get notificationsTab => 'Notifications';

  @override
  String get categories => 'Workspace Categories';

  @override
  String get addCategory => 'Add Category';

  @override
  String get categoryName => 'Category Name';

  @override
  String get enterCategoryName => 'Enter category name';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String get confirmDeleteCategory =>
      'Are you sure you want to delete this category?';

  @override
  String get categoryAddedSuccess => 'Category added successfully!';

  @override
  String get categoryDeletedSuccess => 'Category deleted successfully!';

  @override
  String get noCategoriesYet => 'No categories added yet.';

  @override
  String get addCategoryHint =>
      'Add categories like Silent Study Rooms, Podcast Studios, etc.';

  @override
  String get addVenue => 'Add Workspace Venue';

  @override
  String get registerVenue => 'Register New Venue';

  @override
  String get venueName => 'Venue Name';

  @override
  String get enterVenueName => 'Enter venue name';

  @override
  String get venueDescription => 'Venue Description';

  @override
  String get enterVenueDescription => 'Enter venue description';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get selectCategoryPlaceholder => 'Choose a category';

  @override
  String get venueImage => 'Venue Image';

  @override
  String get pickFromGallery => 'Gallery';

  @override
  String get takeFromCamera => 'Camera';

  @override
  String get changeImage => 'Change Image';

  @override
  String get roomsCount => 'Number of Rooms / Workstations';

  @override
  String get seatsPerRoomInfo => 'Seats per room: up to 6 seats';

  @override
  String get dailyTimeSlotsInfo =>
      '5 fixed slots: 09:00, 11:00, 13:00, 15:00, 17:00';

  @override
  String get gpsCoordinates => 'GPS Geolocation';

  @override
  String get gpsAutoNotice =>
      'Coordinates are captured automatically via device GPS';

  @override
  String get captureLocation => 'Capture GPS Location';

  @override
  String get fetchingLocation => 'Fetching GPS coordinates...';

  @override
  String get locationCapturedSuccess => 'GPS location captured successfully';

  @override
  String get locationError =>
      'Failed to capture GPS. Please enable location services.';

  @override
  String get saveVenue => 'Save Venue';

  @override
  String get venueAddedSuccess => 'Workspace venue registered successfully!';

  @override
  String get noVenuesYet => 'No venues registered yet.';

  @override
  String get addVenueHint =>
      'Click the button below to register your first co-working space.';

  @override
  String get bookedRooms => 'Booked Rooms & Slots';

  @override
  String get bookingDetails => 'Booking Details';

  @override
  String roomNumber(int number) {
    return 'Room #$number';
  }

  @override
  String seatsBooked(int count) {
    return '$count Seats';
  }

  @override
  String get customer => 'Customer';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time Slot';

  @override
  String get noBookingsYet => 'No bookings received yet.';

  @override
  String get filterByVenue => 'Filter by venue';

  @override
  String get allVenues => 'All Venues';

  @override
  String get realTimeNotifications => 'Real-Time Booking Notifications';

  @override
  String get newBookingNotification => 'New Booking Alert!';

  @override
  String newBookingMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return '$customer booked Room #$room at $venue on $date at $time';
  }

  @override
  String get noNotificationsYet => 'No notifications received yet.';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get sendTestNotification => 'Send Test Notification';

  @override
  String get testNotificationSent => 'Test notification sent successfully!';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get retry => 'Retry';

  @override
  String get error => 'An error occurred';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get minRoomsValidation => 'At least 1 room is required';

  @override
  String get pleaseSelectImage => 'Please select or capture a venue image';

  @override
  String get pleaseCaptureGps => 'Please capture GPS location before saving';

  @override
  String get pleaseSelectCategory => 'Please select a workspace category';

  @override
  String get confirmDeleteVenue =>
      'Are you sure you want to delete this venue?';

  @override
  String get editVenue => 'Edit Workspace Venue';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get venueUpdatedSuccess => 'Venue updated successfully!';

  @override
  String get edit => 'Edit';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get status => 'Status';

  @override
  String get close => 'Close';

  @override
  String get openInGoogleMaps => 'Open in Google Maps';

  @override
  String get unableToOpenMaps => 'Could not open Google Maps';

  @override
  String get imageLoadError => 'Could not load selected image';

  @override
  String get seatsPerRoom => 'Seats per Room (Max 6)';

  @override
  String get defaultCustomerName => 'Customer';

  @override
  String get notifBookingCreatedTitle => 'New Booking';

  @override
  String get notifBookingCancelledTitle => 'Booking Cancelled';

  @override
  String notifBookingCancelledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return '$customer cancelled Room #$room at $venue on $date at $time';
  }

  @override
  String get notifBookingRescheduledTitle => 'Booking Rescheduled';

  @override
  String notifBookingRescheduledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  ) {
    return '$customer rescheduled Room #$room at $venue to $date at $time';
  }

  @override
  String notifBookingRescheduledDetailMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
    String oldDate,
    String oldTime,
  ) {
    return '$customer rescheduled Room #$room at $venue to $date at $time (was $oldDate $oldTime)';
  }

  @override
  String get notifSeatsUpdatedTitle => 'Seats Updated';

  @override
  String notifSeatsUpdatedMessage(String customer, int room, String venue) {
    return '$customer updated seats for Room #$room at $venue';
  }

  @override
  String notifSeatsUpdatedDetailMessage(
    String customer,
    int room,
    String venue,
    int oldSeats,
    int newSeats,
  ) {
    return '$customer updated seats for Room #$room at $venue from $oldSeats to $newSeats';
  }

  @override
  String get categoryAlreadyExists =>
      'A category with this name already exists';
}
