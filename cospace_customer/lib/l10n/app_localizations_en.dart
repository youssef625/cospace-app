// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CoSpace';

  @override
  String get login => 'Login';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get dontHaveAccount => 'Don\'t have an account?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get searchByVenueName => 'Search by venue name...';

  @override
  String get categories => 'Categories';

  @override
  String get venues => 'Venues';

  @override
  String get venueDetails => 'Venue Details';

  @override
  String get rooms => 'Rooms';

  @override
  String get description => 'Description';

  @override
  String get location => 'Location';

  @override
  String get bookNow => 'Book Now';

  @override
  String get amountOfGuests => 'Amount of guests';

  @override
  String get reservationDate => 'Reservation date';

  @override
  String get availableTimeSlots => 'Available time slots';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get bookingSuccess => 'Booking confirmed successfully!';

  @override
  String get bookingFailed => 'Booking failed. This slot may have been taken.';

  @override
  String get slotAlreadyBooked => 'This time slot is already booked.';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String get noVenuesAvailable => 'No venues available in this category.';

  @override
  String get seats => 'Seats';

  @override
  String get selected => 'Selected';

  @override
  String get available => 'Available';

  @override
  String get booked => 'Booked';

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
  String get logout => 'Logout';

  @override
  String get maxSeatsReached => 'Maximum 6 seats allowed.';

  @override
  String get minSeatsReached => 'Minimum 1 seat required.';

  @override
  String get loginRequired => 'Please login to continue.';

  @override
  String get invalidCredentials => 'Invalid email or password.';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get invalidPassword => 'Password must be at least 6 characters.';

  @override
  String get invalidPhone => 'Enter a valid phone number.';

  @override
  String get emailAlreadyInUse => 'This email is already registered.';

  @override
  String get userDisabled => 'This account has been disabled.';

  @override
  String get tooManyRequests => 'Too many attempts. Try again later.';

  @override
  String get networkError => 'Network error. Check your connection.';

  @override
  String get authFailed => 'Something went wrong. Please try again.';

  @override
  String get registrationSuccess => 'Account created successfully!';

  @override
  String get selectRoom => 'Select a room';

  @override
  String get selectDate => 'Select a date';

  @override
  String get selectTimeSlot => 'Select a time slot';

  @override
  String get skip => 'Skip';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get noBookingsYet => 'No bookings yet';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String confirmCancelBooking(String venueName) {
    return 'Are you sure you want to cancel your booking at $venueName?';
  }

  @override
  String get back => 'Back';

  @override
  String get confirmCancel => 'Confirm Cancel';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String roomLabel(int number) {
    return 'Room $number';
  }

  @override
  String seatsCountLabel(int count) {
    return '$count seats';
  }

  @override
  String get editBooking => 'Edit Booking';

  @override
  String get seatsGuestsLabel => 'Number of seats / guests';

  @override
  String get rescheduleBooking => 'Change date & time';

  @override
  String bookingDateLabel(String date) {
    return 'Booking date: $date';
  }

  @override
  String get timeSlotLabel => 'Time slot';

  @override
  String get confirmReschedule => 'Confirm Reschedule';

  @override
  String get saveSeats => 'Save Seats';

  @override
  String get bookingCancelledSuccess => 'Booking cancelled successfully';

  @override
  String get bookingCancelFailed => 'Failed to cancel booking';

  @override
  String get seatsUpdatedSuccess => 'Seats updated successfully';

  @override
  String get seatsUpdateFailed => 'Failed to update seats';

  @override
  String get bookingRescheduledSuccess => 'Booking rescheduled successfully';

  @override
  String get bookingRescheduleFailed => 'Failed to reschedule booking';

  @override
  String get bookingsLoadFailed => 'Failed to load bookings';

  @override
  String get retry => 'Retry';

  @override
  String get all => 'All';

  @override
  String get openInGoogleMaps => 'Open in Google Maps';

  @override
  String get getDirections => 'Directions';

  @override
  String get unableToOpenMaps => 'Could not open Google Maps';
}
