import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_customer/features/auth/model/auth_repository.dart';
import 'package:cospace_customer/features/auth/model/customer_user_model.dart';
import 'package:cospace_customer/features/auth/view_model/auth_cubit.dart';
import 'package:cospace_customer/features/auth/view_model/auth_state.dart';
import 'package:cospace_customer/features/reservation/model/booking_model.dart';
import 'package:cospace_customer/features/reservation/model/reservation_repository.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_cubit.dart';
import 'package:cospace_customer/features/reservation/view_model/customer_bookings_state.dart';

class _ThrowingAuthRepository extends AuthRepository {
  @override
  Future<CustomerUserModel?> restoreSession() async {
    throw Exception('Simulated offline FirebaseException');
  }
}

class _FakeReservationRepository extends ReservationRepository {
  final controller = StreamController<List<BookingModel>>.broadcast();
  bool failWithSlotTaken = false;

  @override
  Stream<List<BookingModel>> watchCustomerBookings({
    required String customerId,
  }) =>
      controller.stream;

  @override
  Future<void> cancelBooking(String bookingId) async {}

  @override
  Future<void> rescheduleBooking({
    required BookingModel oldBooking,
    required String newDate,
    required String newTimeSlot,
    int? newRoomNumber,
    int? newSeatsCount,
  }) async {
    if (failWithSlotTaken) {
      throw const SlotAlreadyBookedException();
    }
  }

  Future<void> dispose() => controller.close();
}

void main() {
  const sampleBooking = BookingModel(
    id: 'v1_room1_2026-12-20_09:00',
    venueId: 'v1',
    venueName: 'Hub One',
    customerId: 'cust_1',
    roomNumber: 1,
    seatsCount: 2,
    date: '2026-12-20',
    timeSlot: '09:00',
  );

  group('AuthCubit startup recovery', () {
    test('transitions to AuthUnauthenticated when restoreSession throws non-AuthFailure',
        () async {
      final cubit = AuthCubit(authRepository: _ThrowingAuthRepository());
      await cubit.checkAuthStatus();
      expect(cubit.state, isA<AuthUnauthenticated>());
      await cubit.close();
    });
  });

  group('CustomerBookingsCubit', () {
    late _FakeReservationRepository repository;
    late CustomerBookingsCubit cubit;

    setUp(() {
      repository = _FakeReservationRepository();
      cubit = CustomerBookingsCubit(repository: repository);
    });

    tearDown(() async {
      await cubit.close();
      await repository.dispose();
    });

    test('returns false on SlotAlreadyBookedException and clears notice on stream update',
        () async {
      cubit.watchBookings('cust_1');
      repository.controller.add([sampleBooking]);
      await Future<void>.delayed(Duration.zero);

      repository.failWithSlotTaken = true;
      final success = await cubit.reschedule(
        oldBooking: sampleBooking,
        newDate: '2026-12-21',
        newTimeSlot: '11:00',
      );
      expect(success, false);
      expect(cubit.state.actionStatus, BookingActionStatus.failure);
      expect(cubit.state.notice, CustomerBookingNotice.slotAlreadyBooked);

      // Next stream snapshot must clear transient notice so SnackBars don't repeat
      repository.controller.add([sampleBooking]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.notice, isNull);
    });

    test('sets hasLoadError on stream error', () async {
      cubit.watchBookings('cust_1');
      repository.controller.addError(Exception('Network down'));
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isLoading, false);
      expect(cubit.state.hasLoadError, true);
    });

    test('cancelBooking updates booking status optimistically in state.bookings',
        () async {
      cubit.watchBookings('cust_1');
      repository.controller.add([sampleBooking]);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.bookings.single.isCancelled, false);

      final success = await cubit.cancelBooking(
        sampleBooking,
        customerName: 'Edge Tester',
      );
      expect(success, true);
      expect(cubit.state.bookings.single.isCancelled, true);
      expect(cubit.state.notice, CustomerBookingNotice.cancelledSuccess);
    });
  });

  group('ReservationRepository local validation & cancelled slot re-booking', () {
    test('rejects empty venueId/date and allows re-booking a cancelled slot locally',
        () async {
      final repo = ReservationRepository();

      expect(
        () => repo.bookRoomInRealTime(
          sampleBooking.copyWith(venueId: ''),
        ),
        throwsArgumentError,
      );
      expect(
        () => repo.bookRoomInRealTime(
          sampleBooking.copyWith(date: ''),
        ),
        throwsArgumentError,
      );

      final booking = sampleBooking.copyWith(
        venueId: 'rebook_test_venue',
        date: '2026-12-25',
      );
      await repo.bookRoomInRealTime(booking);
      expect(
        () => repo.bookRoomInRealTime(booking),
        throwsA(isA<SlotAlreadyBookedException>()),
      );

      await repo.cancelBooking(booking.uniqueSlotLockId);
      // Should succeed now that the slot is cancelled
      await repo.bookRoomInRealTime(
        booking.copyWith(customerId: 'cust_2'),
      );
    });
  });
}
