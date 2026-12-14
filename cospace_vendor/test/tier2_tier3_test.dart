import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_vendor/core/services/image_compressor.dart';
import 'package:cospace_vendor/core/services/location_service.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';
import 'package:cospace_vendor/features/bookings/view/booking_details_sheet.dart';
import 'package:cospace_vendor/features/categories/model/categories_repository.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_cubit.dart';
import 'package:cospace_vendor/features/categories/view_model/categories_state.dart';
import 'package:cospace_vendor/features/notifications/model/notifications_repository.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_cubit.dart';
import 'package:cospace_vendor/features/notifications/view_model/notifications_state.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/venues/model/venues_repository.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_cubit.dart';
import 'package:cospace_vendor/features/venues/view_model/venues_state.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_gps_location_field.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_image_picker_widget.dart';
import 'package:cospace_vendor/features/venues/widgets/venue_summary_card.dart';
import 'package:cospace_vendor/l10n/app_localizations.dart';

class _FailingVenuesRepository extends VenuesRepository {
  final controller = StreamController<List<VenueModel>>.broadcast();

  @override
  Stream<List<VenueModel>> getVenuesStream() => controller.stream;

  @override
  Future<String> addVenue(VenueModel venue) async {
    throw Exception('Firestore write failed');
  }

  Future<void> dispose() => controller.close();
}

class _FailingCategoriesRepository extends CategoriesRepository {
  final controller = StreamController<List<CategoryModel>>.broadcast();

  @override
  Stream<List<CategoryModel>> getCategoriesStream() => controller.stream;

  @override
  Future<String> addCategory(String name) async {
    throw Exception('Category write failed');
  }

  Future<void> dispose() => controller.close();
}

class _FakeNotificationsRepository extends NotificationsRepository {
  final controller = StreamController<List<VendorNotificationModel>>.broadcast();

  @override
  Stream<List<VendorNotificationModel>> getNotificationsStream() =>
      controller.stream;

  Future<void> dispose() => controller.close();
}

void main() {
  const sampleVenue = VenueModel(
    id: 'v_long',
    name: 'Very Long Co-Working Space Name For Testing Horizontal Layout Overflow',
    description: 'Description',
    categoryId: 'cat_1',
    imageUrl: '',
    roomsCount: 12,
    lat: 30.04442,
    lng: 31.23571,
  );

  const sampleReservation = ReservationModel(
    id: 'res_long',
    venueId: 'v_long',
    venueName: 'Very Long Co-Working Space Name For Testing Horizontal Layout Overflow',
    customerId: 'AbCdEfGhIjKlMnOpQrStUvWxYz123456',
    roomNumber: 4,
    seatsCount: 6,
    reservationDate: '2026-12-20',
    timeSlot: '13:00',
    status: 'confirmed',
  );

  group('Vendor Cubits error propagation', () {
    test('VenuesCubit.addVenue rethrows without wiping VenuesLoaded state',
        () async {
      final repo = _FailingVenuesRepository();
      final cubit = VenuesCubit(repository: repo)..listenToVenues();
      repo.controller.add([sampleVenue]);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<VenuesLoaded>());
      await expectLater(cubit.addVenue(sampleVenue), throwsException);
      expect(cubit.state, isA<VenuesLoaded>());

      await cubit.close();
      await repo.dispose();
    });

    test('CategoriesCubit.addCategory rethrows without wiping CategoriesLoaded state',
        () async {
      final repo = _FailingCategoriesRepository();
      final cubit = CategoriesCubit(repository: repo)..listenToCategories();
      repo.controller.add([const CategoryModel(id: 'c1', name: 'Study')]);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<CategoriesLoaded>());
      await expectLater(cubit.addCategory('New Cat'), throwsException);
      expect(cubit.state, isA<CategoriesLoaded>());

      await cubit.close();
      await repo.dispose();
    });

    test('NotificationsCubit emits NotificationsError on stream failure',
        () async {
      final repo = _FakeNotificationsRepository();
      final cubit = NotificationsCubit(repository: repo)..listenToNotifications();
      repo.controller.addError(Exception('Permission denied'));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<NotificationsError>());

      await cubit.close();
      await repo.dispose();
    });

    test('NotificationsCubit emits latestIncoming and increments incomingAlertId on new unread notification',
        () async {
      final repo = _FakeNotificationsRepository();
      final cubit = NotificationsCubit(repository: repo)..listenToNotifications();
      repo.controller.add(const []);
      await Future<void>.delayed(Duration.zero);

      final initialLoaded = cubit.state as NotificationsLoaded;
      expect(initialLoaded.latestIncoming, isNull);
      expect(initialLoaded.incomingAlertId, 0);

      final incoming = VendorNotificationModel(
        id: 'notif_1',
        venueId: 'v_1',
        venueName: 'Focus Hub',
        customerName: 'Omar',
        roomNumber: 2,
        reservationDate: '2026-12-20',
        timeSlot: '11:00',
        createdAt: DateTime(2026, 12, 20),
        isRead: false,
      );
      repo.controller.add([incoming]);
      await Future<void>.delayed(Duration.zero);

      final updated = cubit.state as NotificationsLoaded;
      expect(updated.latestIncoming?.id, 'notif_1');
      expect(updated.incomingAlertId, 1);

      await cubit.close();
      await repo.dispose();
    });

    test('compressImageToDataUri returns JPEG Base64 data URI on VM/native',
        () async {
      final uri = await compressImageToDataUri(Uint8List.fromList([1, 2, 3, 4]));
      expect(uri.startsWith('data:image/jpeg;base64,'), isTrue);
    });
  });

  group('Overflow fixes at 393px phone width', () {
    testWidgets('VenueSummaryCard and BookingDetailsSheet render without RenderFlex overflow',
        (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    VenueSummaryCard(
                      venue: sampleVenue,
                      categoryName: 'Executive Conference Rooms',
                      onEdit: () {},
                      onDelete: () {},
                    ),
                    const BookingDetailsSheet(reservation: sampleReservation),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  group('Google Maps URI & VenueImagePickerWidget error state', () {
    test('LocationService.googleMapsUri formats HTTPS Google Maps search URL', () {
      final uri = LocationService.googleMapsUri(29.83854, 31.31638);
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
      expect(uri.queryParameters['api'], '1');
      expect(uri.queryParameters['query'], '29.83854,31.31638');
    });

    testWidgets('VenueImagePickerWidget shows broken image error instead of placeholder for corrupt Base64',
        (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          enableScaleWH: () => false,
          enableScaleText: () => false,
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: SingleChildScrollView(
                child: VenueImagePickerWidget(
                  initialImagePath: 'data:image/jpeg;base64,not_valid_base64!!!',
                  onImageSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(find.text('Could not load selected image'), findsOneWidget);
      expect(find.text('Please select or capture a venue image'), findsNothing);
    });

    test('CategoriesCubit.addCategory blocks exact and case-insensitive duplicates',
        () async {
      final repo = _FailingCategoriesRepository();
      final cubit = CategoriesCubit(repository: repo)..listenToCategories();
      repo.controller.add([
        const CategoryModel(id: 'cat_1', name: 'Silent Study Rooms'),
      ]);
      await Future<void>.delayed(Duration.zero);

      await expectLater(
        cubit.addCategory('Silent Study Rooms'),
        throwsA(isA<DuplicateCategoryException>()),
      );
      await expectLater(
        cubit.addCategory('  silent study rooms  '),
        throwsA(isA<DuplicateCategoryException>()),
      );

      await cubit.close();
      await repo.dispose();
    });

    testWidgets('VenueGpsLocationField shows Open in Google Maps only when coordinates are captured',
        (tester) async {
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(393, 852),
          enableScaleWH: () => false,
          enableScaleText: () => false,
          builder: (_, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: Scaffold(
              body: Column(
                children: [
                  VenueGpsLocationField(
                    onLocationCaptured: (_, _) {},
                  ),
                  VenueGpsLocationField(
                    initialCoordinates: const GpsCoordinates(
                      latitude: 29.83854,
                      longitude: 31.31638,
                    ),
                    onLocationCaptured: (_, _) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open in Google Maps'), findsOneWidget);
      expect(find.text('29.83854, 31.31638'), findsOneWidget);
    });

    test('ReservationModel.copyWith enriches legacy customerName cleanly', () {
      const legacy = ReservationModel(
        id: 'res_old',
        venueId: 'v1',
        venueName: 'youssef 22',
        customerId: 'OExDD8SNCgbAzXpWJ2ljr6GN0uG2',
        roomNumber: 3,
        seatsCount: 1,
        reservationDate: '2026-12-23',
        timeSlot: '13:00',
      );
      expect(legacy.displayCustomer, 'OExDD8SNCgbAzXpWJ2ljr6GN0uG2');
      final enriched = legacy.copyWith(customerName: 'Edge Tester');
      expect(enriched.displayCustomer, 'Edge Tester');
    });
  });
}
