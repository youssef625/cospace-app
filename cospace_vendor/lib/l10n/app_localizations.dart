import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'CoSpace Vendor'**
  String get appTitle;

  /// No description provided for @vendorDashboard.
  ///
  /// In en, this message translates to:
  /// **'Vendor Dashboard'**
  String get vendorDashboard;

  /// No description provided for @venuesTab.
  ///
  /// In en, this message translates to:
  /// **'Venues'**
  String get venuesTab;

  /// No description provided for @categoriesTab.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTab;

  /// No description provided for @bookingsTab.
  ///
  /// In en, this message translates to:
  /// **'Bookings'**
  String get bookingsTab;

  /// No description provided for @notificationsTab.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTab;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Workspace Categories'**
  String get categories;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @categoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get categoryName;

  /// No description provided for @enterCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Enter category name'**
  String get enterCategoryName;

  /// No description provided for @deleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category'**
  String get deleteCategory;

  /// No description provided for @confirmDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this category?'**
  String get confirmDeleteCategory;

  /// No description provided for @categoryAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category added successfully!'**
  String get categoryAddedSuccess;

  /// No description provided for @categoryDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category deleted successfully!'**
  String get categoryDeletedSuccess;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories added yet.'**
  String get noCategoriesYet;

  /// No description provided for @addCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Add categories like Silent Study Rooms, Podcast Studios, etc.'**
  String get addCategoryHint;

  /// No description provided for @addVenue.
  ///
  /// In en, this message translates to:
  /// **'Add Workspace Venue'**
  String get addVenue;

  /// No description provided for @registerVenue.
  ///
  /// In en, this message translates to:
  /// **'Register New Venue'**
  String get registerVenue;

  /// No description provided for @venueName.
  ///
  /// In en, this message translates to:
  /// **'Venue Name'**
  String get venueName;

  /// No description provided for @enterVenueName.
  ///
  /// In en, this message translates to:
  /// **'Enter venue name'**
  String get enterVenueName;

  /// No description provided for @venueDescription.
  ///
  /// In en, this message translates to:
  /// **'Venue Description'**
  String get venueDescription;

  /// No description provided for @enterVenueDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter venue description'**
  String get enterVenueDescription;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @selectCategoryPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Choose a category'**
  String get selectCategoryPlaceholder;

  /// No description provided for @venueImage.
  ///
  /// In en, this message translates to:
  /// **'Venue Image'**
  String get venueImage;

  /// No description provided for @pickFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pickFromGallery;

  /// No description provided for @takeFromCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get takeFromCamera;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @roomsCount.
  ///
  /// In en, this message translates to:
  /// **'Number of Rooms / Workstations'**
  String get roomsCount;

  /// No description provided for @seatsPerRoomInfo.
  ///
  /// In en, this message translates to:
  /// **'Seats per room: up to 6 seats'**
  String get seatsPerRoomInfo;

  /// No description provided for @dailyTimeSlotsInfo.
  ///
  /// In en, this message translates to:
  /// **'5 fixed slots: 09:00, 11:00, 13:00, 15:00, 17:00'**
  String get dailyTimeSlotsInfo;

  /// No description provided for @gpsCoordinates.
  ///
  /// In en, this message translates to:
  /// **'GPS Geolocation'**
  String get gpsCoordinates;

  /// No description provided for @gpsAutoNotice.
  ///
  /// In en, this message translates to:
  /// **'Coordinates are captured automatically via device GPS'**
  String get gpsAutoNotice;

  /// No description provided for @captureLocation.
  ///
  /// In en, this message translates to:
  /// **'Capture GPS Location'**
  String get captureLocation;

  /// No description provided for @fetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching GPS coordinates...'**
  String get fetchingLocation;

  /// No description provided for @locationCapturedSuccess.
  ///
  /// In en, this message translates to:
  /// **'GPS location captured successfully'**
  String get locationCapturedSuccess;

  /// No description provided for @locationError.
  ///
  /// In en, this message translates to:
  /// **'Failed to capture GPS. Please enable location services.'**
  String get locationError;

  /// No description provided for @saveVenue.
  ///
  /// In en, this message translates to:
  /// **'Save Venue'**
  String get saveVenue;

  /// No description provided for @venueAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Workspace venue registered successfully!'**
  String get venueAddedSuccess;

  /// No description provided for @noVenuesYet.
  ///
  /// In en, this message translates to:
  /// **'No venues registered yet.'**
  String get noVenuesYet;

  /// No description provided for @addVenueHint.
  ///
  /// In en, this message translates to:
  /// **'Click the button below to register your first co-working space.'**
  String get addVenueHint;

  /// No description provided for @bookedRooms.
  ///
  /// In en, this message translates to:
  /// **'Booked Rooms & Slots'**
  String get bookedRooms;

  /// No description provided for @bookingDetails.
  ///
  /// In en, this message translates to:
  /// **'Booking Details'**
  String get bookingDetails;

  /// No description provided for @roomNumber.
  ///
  /// In en, this message translates to:
  /// **'Room #{number}'**
  String roomNumber(int number);

  /// No description provided for @seatsBooked.
  ///
  /// In en, this message translates to:
  /// **'{count} Seats'**
  String seatsBooked(int count);

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time Slot'**
  String get time;

  /// No description provided for @noBookingsYet.
  ///
  /// In en, this message translates to:
  /// **'No bookings received yet.'**
  String get noBookingsYet;

  /// No description provided for @filterByVenue.
  ///
  /// In en, this message translates to:
  /// **'Filter by venue'**
  String get filterByVenue;

  /// No description provided for @allVenues.
  ///
  /// In en, this message translates to:
  /// **'All Venues'**
  String get allVenues;

  /// No description provided for @realTimeNotifications.
  ///
  /// In en, this message translates to:
  /// **'Real-Time Booking Notifications'**
  String get realTimeNotifications;

  /// No description provided for @newBookingNotification.
  ///
  /// In en, this message translates to:
  /// **'New Booking Alert!'**
  String get newBookingNotification;

  /// No description provided for @newBookingMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} booked Room #{room} at {venue} on {date} at {time}'**
  String newBookingMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  );

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications received yet.'**
  String get noNotificationsYet;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @sendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get sendTestNotification;

  /// No description provided for @testNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent successfully!'**
  String get testNotificationSent;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get error;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light Mode'**
  String get lightMode;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @minRoomsValidation.
  ///
  /// In en, this message translates to:
  /// **'At least 1 room is required'**
  String get minRoomsValidation;

  /// No description provided for @pleaseSelectImage.
  ///
  /// In en, this message translates to:
  /// **'Please select or capture a venue image'**
  String get pleaseSelectImage;

  /// No description provided for @pleaseCaptureGps.
  ///
  /// In en, this message translates to:
  /// **'Please capture GPS location before saving'**
  String get pleaseCaptureGps;

  /// No description provided for @pleaseSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Please select a workspace category'**
  String get pleaseSelectCategory;

  /// No description provided for @confirmDeleteVenue.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this venue?'**
  String get confirmDeleteVenue;

  /// No description provided for @editVenue.
  ///
  /// In en, this message translates to:
  /// **'Edit Workspace Venue'**
  String get editVenue;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @venueUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Venue updated successfully!'**
  String get venueUpdatedSuccess;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @openInGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInGoogleMaps;

  /// No description provided for @unableToOpenMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not open Google Maps'**
  String get unableToOpenMaps;

  /// No description provided for @imageLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load selected image'**
  String get imageLoadError;

  /// No description provided for @seatsPerRoom.
  ///
  /// In en, this message translates to:
  /// **'Seats per Room (Max 6)'**
  String get seatsPerRoom;

  /// No description provided for @defaultCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get defaultCustomerName;

  /// No description provided for @notifBookingCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'New Booking'**
  String get notifBookingCreatedTitle;

  /// No description provided for @notifBookingCancelledTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking Cancelled'**
  String get notifBookingCancelledTitle;

  /// No description provided for @notifBookingCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} cancelled Room #{room} at {venue} on {date} at {time}'**
  String notifBookingCancelledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  );

  /// No description provided for @notifBookingRescheduledTitle.
  ///
  /// In en, this message translates to:
  /// **'Booking Rescheduled'**
  String get notifBookingRescheduledTitle;

  /// No description provided for @notifBookingRescheduledMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} rescheduled Room #{room} at {venue} to {date} at {time}'**
  String notifBookingRescheduledMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
  );

  /// No description provided for @notifBookingRescheduledDetailMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} rescheduled Room #{room} at {venue} to {date} at {time} (was {oldDate} {oldTime})'**
  String notifBookingRescheduledDetailMessage(
    String customer,
    int room,
    String venue,
    String date,
    String time,
    String oldDate,
    String oldTime,
  );

  /// No description provided for @notifSeatsUpdatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Seats Updated'**
  String get notifSeatsUpdatedTitle;

  /// No description provided for @notifSeatsUpdatedMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} updated seats for Room #{room} at {venue}'**
  String notifSeatsUpdatedMessage(String customer, int room, String venue);

  /// No description provided for @notifSeatsUpdatedDetailMessage.
  ///
  /// In en, this message translates to:
  /// **'{customer} updated seats for Room #{room} at {venue} from {oldSeats} to {newSeats}'**
  String notifSeatsUpdatedDetailMessage(
    String customer,
    int room,
    String venue,
    int oldSeats,
    int newSeats,
  );

  /// No description provided for @categoryAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'A category with this name already exists'**
  String get categoryAlreadyExists;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
