import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_customer/core/constants/app_constants.dart';
import 'package:cospace_customer/core/services/maps_service.dart';
import 'package:cospace_customer/features/auth/view_model/auth_cubit.dart';
import 'package:cospace_customer/features/home/model/venue_model.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/model/reservation_repository.dart';
import 'package:cospace_customer/features/reservation/view/venue_details_screen.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_cubit.dart';
import 'package:cospace_customer/features/reservation/view_model/reservation_state.dart';
import 'package:cospace_customer/features/reservation/widgets/reservation_date_picker.dart';
import 'package:cospace_customer/l10n/app_localizations.dart';

class _FakeVenueReservationRepository extends ReservationRepository {
  final controller = StreamController<List<BookingModel>>.broadcast();

  @override
  Stream<List<BookingModel>> watchVenueBookings({required String venueId}) =>
      controller.stream;

  Future<void> dispose() => controller.close();
}

void main() {
  const sampleVenue = VenueModel(
    id: 'venue_test',
    name: 'Focus Hub Workspace',
    description: 'Quiet rooms with fast internet',
    categoryId: 'cat_1',
    imageUrl: '',
    roomsCount: 4,
    lat: 30.0444,
    lng: 31.2357,
  );

  group('ReservationCubit logic', () {
    late _FakeVenueReservationRepository repository;
    late ReservationCubit cubit;
    final morningNow = DateTime(2026, 12, 12, 10, 0);

    setUp(() {
      repository = _FakeVenueReservationRepository();
      cubit = ReservationCubit(
        reservationRepository: repository,
        nowProvider: () => morningNow,
      );
    });

    tearDown(() async {
      await cubit.close();
      await repository.dispose();
    });

    test('blocks past slots, auto-selects Room 1, and clears slot on live conflict',
        () async {
      const today = '2026-12-12';
      cubit.startBooking(venueId: 'venue_test', roomsCount: 4);

      var loaded = cubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedRoomNumber, 1);
      expect(loaded.selectedDate, today);
      expect(loaded.isSlotPast('09:00', now: morningNow), true);
      expect(loaded.isSlotPast('11:00', now: morningNow), false);

      // Past slot 09:00 cannot be selected
      cubit.selectTimeSlot('09:00');
      loaded = cubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedTimeSlot, isNull);

      // Upcoming slot 11:00 can be selected
      cubit.selectTimeSlot('11:00');
      loaded = cubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedTimeSlot, '11:00');

      // Another customer books 11:00 in real time -> selectedTimeSlot clears!
      repository.controller.add([
        const BookingModel(
          id: 'b1',
          venueId: 'venue_test',
          venueName: 'Focus Hub Workspace',
          customerId: 'other_user',
          roomNumber: 1,
          seatsCount: 2,
          date: today,
          timeSlot: '11:00',
          status: 'confirmed',
        ),
        // Cancelled booking must NOT count as taken
        const BookingModel(
          id: 'b2',
          venueId: 'venue_test',
          venueName: 'Focus Hub Workspace',
          customerId: 'other_user_2',
          roomNumber: 1,
          seatsCount: 2,
          date: today,
          timeSlot: '13:00',
          status: 'cancelled',
        ),
      ]);
      await Future<void>.delayed(Duration.zero);

      loaded = cubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedTimeSlot, isNull);
      expect(loaded.availableSlotsCount(1, now: morningNow), 3);

      // Book all remaining upcoming slots in Room 2 -> isRoomFullyBooked(2) == true
      repository.controller.add(
        AppConstants.dailyFixedTimeSlots
            .map(
              (slot) => BookingModel(
                id: 'r2_$slot',
                venueId: 'venue_test',
                venueName: 'Focus Hub Workspace',
                customerId: 'other',
                roomNumber: 2,
                seatsCount: 1,
                date: today,
                timeSlot: slot,
              ),
            )
            .toList(),
      );
      await Future<void>.delayed(Duration.zero);

      loaded = cubit.state as ReservationSlotsLoaded;
      expect(loaded.isRoomFullyBooked(2, now: morningNow), true);
    });

    test('advances default date to tomorrow when all today slots have passed (e.g. 18:30)',
        () async {
      final eveningNow = DateTime(2026, 12, 12, 18, 30);
      final eveningCubit = ReservationCubit(
        reservationRepository: repository,
        nowProvider: () => eveningNow,
      );

      eveningCubit.startBooking(venueId: 'venue_test', roomsCount: 4);
      var loaded = eveningCubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedDate, '2026-12-13');
      expect(loaded.isSlotPast('09:00', now: eveningNow), false);

      // Switching back to today disables all 5 past slots & never marks rooms red Booked
      eveningCubit.selectDate('2026-12-12');
      loaded = eveningCubit.state as ReservationSlotsLoaded;
      expect(loaded.isSlotPast('09:00', now: eveningNow), true);
      expect(loaded.isSlotPast('17:00', now: eveningNow), true);
      expect(loaded.isRoomFullyBooked(1, now: eveningNow), false);

      eveningCubit.selectTimeSlot('09:00');
      loaded = eveningCubit.state as ReservationSlotsLoaded;
      expect(loaded.selectedTimeSlot, isNull);

      await eveningCubit.close();
    });
    test('ReservationDatePicker formats English ordinal dates like June, 9th', () {
      expect(ReservationDatePicker.formatDate('2026-06-09', 'en'), 'June, 9th');
      expect(
        ReservationDatePicker.formatDate('2026-12-01', 'en'),
        'December, 1st',
      );
      expect(
        ReservationDatePicker.formatDate('2026-12-12', 'en'),
        'December, 12th',
      );
      expect(
        ReservationDatePicker.formatDate('2026-12-23', 'en'),
        'December, 23rd',
      );
    });

    test('VenueModel seatsPerRoom defaults to 6, clamps 1..6, and ReservationCubit enforces maxSeats',
        () async {
      final legacyVenue = VenueModel.fromJson(const {
        'id': 'v_legacy',
        'name': 'Legacy',
        'description': 'Desc',
        'categoryId': 'cat_1',
        'imageUrl': '',
        'roomsCount': 2,
        'lat': 30.0,
        'lng': 31.0,
      });
      expect(legacyVenue.seatsPerRoom, 6);

      final clampedLow = VenueModel.fromJson({
        ...legacyVenue.toJson(),
        'seatsPerRoom': 0,
      });
      final clampedHigh = VenueModel.fromJson({
        ...legacyVenue.toJson(),
        'seatsPerRoom': 12,
      });
      expect(clampedLow.seatsPerRoom, 1);
      expect(clampedHigh.seatsPerRoom, 6);

      final limitedCubit = ReservationCubit(reservationRepository: repository);
      limitedCubit.startBooking(venueId: 'v_4', roomsCount: 2, maxSeats: 4);
      for (var i = 0; i < 6; i++) {
        limitedCubit.incrementGuestSeats();
      }
      final loaded = limitedCubit.state as ReservationSlotsLoaded;
      expect(loaded.maxSeats, 4);
      expect(loaded.seatsCount, 4);
      await limitedCubit.close();
    });

    test('MapsService builds valid search and directions URIs for Google Maps', () {
      final searchUri = MapsService.googleMapsUri(29.83854, 31.31638);
      expect(searchUri.scheme, 'https');
      expect(searchUri.host, 'www.google.com');
      expect(searchUri.path, '/maps/search/');
      expect(searchUri.queryParameters['api'], '1');
      expect(searchUri.queryParameters['query'], '29.83854,31.31638');

      final dirUri = MapsService.googleMapsDirectionsUri(29.83854, 31.31638);
      expect(dirUri.scheme, 'https');
      expect(dirUri.host, 'www.google.com');
      expect(dirUri.path, '/maps/dir/');
      expect(dirUri.queryParameters['api'], '1');
      expect(dirUri.queryParameters['destination'], '29.83854,31.31638');
    });
  });

  group('VenueDetailsScreen responsive layout', () {
    Future<void> pumpAtSize(WidgetTester tester, Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repo = _FakeVenueReservationRepository();
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => AuthCubit()),
            BlocProvider(
              create: (_) => ReservationCubit(reservationRepository: repo),
            ),
          ],
          child: ScreenUtilInit(
            designSize: const Size(393, 852),
            enableScaleWH: () => size.width <= 500,
            enableScaleText: () => size.width <= 500,
            builder: (_, _) => const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: VenueDetailsScreen(venue: sampleVenue),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('renders cleanly on mobile 393x852 without 4/5 or 5/5 pills or overflow',
        (tester) async {
      await pumpAtSize(tester, const Size(393, 852));

      expect(tester.takeException(), isNull);
      expect(find.text('Focus Hub Workspace'), findsOneWidget);
      expect(find.text('Room 1'), findsOneWidget);
      expect(find.text('Room 4'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);
      expect(find.textContaining('/5'), findsNothing);
      expect(find.byType(ReservationDatePicker), findsOneWidget);
    });

    testWidgets('renders 2-column layout cleanly on desktop 1280x800 without overflow',
        (tester) async {
      await pumpAtSize(tester, const Size(1280, 800));

      expect(tester.takeException(), isNull);
      expect(find.text('Focus Hub Workspace'), findsOneWidget);
      expect(find.text('Room 1'), findsOneWidget);
      expect(find.text('Room 4'), findsOneWidget);
      expect(find.text('Directions'), findsOneWidget);
      expect(find.textContaining('/5'), findsNothing);
      expect(find.byType(ReservationDatePicker), findsOneWidget);
    });
  });
}
