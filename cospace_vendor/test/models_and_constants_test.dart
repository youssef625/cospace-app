import 'package:flutter_test/flutter_test.dart';
import 'package:cospace_vendor/core/constants/app_constants.dart';
import 'package:cospace_vendor/features/categories/model/category_model.dart';
import 'package:cospace_vendor/features/venues/model/venue_model.dart';
import 'package:cospace_vendor/features/bookings/model/reservation_model.dart';
import 'package:cospace_vendor/features/notifications/model/vendor_notification_model.dart';

void main() {
  group('AppConstants Domain Rules', () {
    test('maxSeatsPerRoom must be 6', () {
      expect(AppConstants.maxSeatsPerRoom, 6);
    });

    test('dailyFixedTimeSlots must contain exactly 5 fixed slots', () {
      expect(AppConstants.dailyFixedTimeSlots, [
        '09:00',
        '11:00',
        '13:00',
        '15:00',
        '17:00',
      ]);
      expect(AppConstants.dailyFixedTimeSlots.length, 5);
    });

    test('minRoomsCount must be 1', () {
      expect(AppConstants.minRoomsCount, 1);
    });
  });

  group('CategoryModel', () {
    test('toJson and fromJson roundtrip correctly', () {
      const category = CategoryModel(id: 'cat_1', name: 'Silent Study Rooms');
      final json = category.toJson();

      expect(json['name'], 'Silent Study Rooms');

      final reconstructed = CategoryModel.fromJson(json, 'cat_1');
      expect(reconstructed.id, 'cat_1');
      expect(reconstructed.name, 'Silent Study Rooms');
      expect(reconstructed, category);
    });
  });

  group('VenueModel', () {
    test('coordinatesLabel formats lat and lng with 5 decimals', () {
      const venue = VenueModel(
        id: 'venue_1',
        name: 'Tech Hub',
        description: 'Modern co-working space',
        categoryId: 'cat_1',
        imageUrl: 'assets/images/venue.jpg',
        roomsCount: 4,
        lat: 30.044421,
        lng: 31.235712,
      );

      expect(venue.coordinatesLabel, '30.04442, 31.23571');
      expect(venue.roomsCount, 4);

      final json = venue.toJson();
      expect(json['name'], 'Tech Hub');
      expect(json['lat'], 30.044421);
      expect(json['seatsPerRoom'], 6);

      final reconstructed = VenueModel.fromJson(json, 'venue_1');
      expect(reconstructed, venue);
    });

    test('seatsPerRoom defaults to 6 for legacy docs and clamps to 1..6', () {
      final legacy = VenueModel.fromJson(const {
        'id': 'v_old',
        'name': 'Old',
        'description': 'Desc',
        'categoryId': 'cat_1',
        'imageUrl': '',
        'roomsCount': 2,
        'lat': 30.0,
        'lng': 31.0,
      });
      expect(legacy.seatsPerRoom, 6);

      final low = VenueModel.fromJson(const {
        'id': 'v_low',
        'name': 'Low',
        'description': 'Desc',
        'categoryId': 'cat_1',
        'imageUrl': '',
        'roomsCount': 2,
        'seatsPerRoom': 0,
        'lat': 30.0,
        'lng': 31.0,
      });
      final high = VenueModel.fromJson(const {
        'id': 'v_high',
        'name': 'High',
        'description': 'Desc',
        'categoryId': 'cat_1',
        'imageUrl': '',
        'roomsCount': 2,
        'seatsPerRoom': 15,
        'lat': 30.0,
        'lng': 31.0,
      });
      expect(low.seatsPerRoom, 1);
      expect(high.seatsPerRoom, 6);
    });
  });

  group('ReservationModel', () {
    test('uniqueSlotLockId is composite of venue, room, date and slot', () {
      const reservation = ReservationModel(
        id: 'res_1',
        venueId: 'v123',
        venueName: 'Innovate Hub',
        customerId: 'cust_999',
        roomNumber: 2,
        seatsCount: 4,
        reservationDate: '2026-11-20',
        timeSlot: '13:00',
      );

      expect(reservation.uniqueSlotLockId, 'v123_room2_2026-11-20_13:00');

      final json = reservation.toJson();
      final reconstructed = ReservationModel.fromJson(json, 'res_1');
      expect(reconstructed, reservation);
      expect(reservation.displayCustomer, 'cust_999');

      final withName = ReservationModel.fromJson({
        ...json,
        'customerName': 'Edge Tester',
      }, 'res_1');
      expect(withName.displayCustomer, 'Edge Tester');
    });
  });

  group('VendorNotificationModel', () {
    test('parses json with isRead and customerName correctly', () {
      final json = {
        'venueId': 'v1',
        'venueName': 'Downtown CoSpace',
        'customerName': 'Ahmed Ali',
        'roomNumber': 3,
        'reservationDate': '2026-11-25',
        'timeSlot': '09:00',
        'isRead': false,
      };

      final notification = VendorNotificationModel.fromJson(json, 'notif_100');
      expect(notification.id, 'notif_100');
      expect(notification.customerName, 'Ahmed Ali');
      expect(notification.roomNumber, 3);
      expect(notification.isRead, isFalse);
      expect(notification.isCancellation, isFalse);
    });

    test('supports cancellation and modification notification types', () {
      final cancelJson = {
        'type': 'booking_cancelled',
        'venueId': 'v1',
        'venueName': 'Downtown CoSpace',
        'customerName': 'Sara Ahmed',
        'roomNumber': 2,
        'reservationDate': '2026-11-26',
        'timeSlot': '11:00',
        'isRead': false,
      };

      final cancelNotif =
          VendorNotificationModel.fromJson(cancelJson, 'notif_cancel');
      expect(cancelNotif.isCancellation, isTrue);
      expect(cancelNotif.displayTitle, 'إلغاء حجز');
    });

    test('localizedTitle and localizedMessage render EN and AR across all 4 types even with raw Arabic fields',
        () {
      final created = VendorNotificationModel.fromJson({
        'type': 'booking_created',
        'title': 'حجز جديد',
        'message': 'نص عربي ثابت',
        'venueId': 'v1',
        'venueName': 'Focus Hub',
        'customerName': 'Omar',
        'roomNumber': 2,
        'reservationDate': '2026-12-14',
        'timeSlot': '13:00',
      }, 'n1');
      expect(created.localizedTitleForLanguage('en'), 'New Booking');
      expect(
        created.localizedMessageForLanguage('en'),
        'Omar booked Room #2 at Focus Hub on 2026-12-14 at 13:00',
      );
      expect(created.localizedTitleForLanguage('ar'), 'حجز جديد');
      expect(created.localizedMessageForLanguage('ar'), contains('Omar'));

      final cancelled = VendorNotificationModel.fromJson({
        'type': 'booking_cancelled',
        'venueId': 'v1',
        'venueName': 'Focus Hub',
        'customerName': 'Sara',
        'roomNumber': 1,
        'reservationDate': '2026-12-15',
        'timeSlot': '09:00',
      }, 'n2');
      expect(cancelled.localizedTitleForLanguage('en'), 'Booking Cancelled');
      expect(cancelled.localizedTitleForLanguage('ar'), 'إلغاء حجز');
      expect(cancelled.localizedMessageForLanguage('en'), contains('cancelled'));

      final rescheduled = VendorNotificationModel.fromJson({
        'type': 'booking_rescheduled',
        'venueId': 'v1',
        'venueName': 'Focus Hub',
        'customerName': 'Ali',
        'roomNumber': 3,
        'reservationDate': '2026-12-16',
        'timeSlot': '15:00',
        'oldDate': '2026-12-15',
        'oldTimeSlot': '11:00',
      }, 'n3');
      expect(rescheduled.localizedTitleForLanguage('en'), 'Booking Rescheduled');
      expect(rescheduled.localizedMessageForLanguage('en'), contains('was 2026-12-15 11:00'));
      expect(rescheduled.localizedTitleForLanguage('ar'), 'تعديل موعد الحجز');

      final seatsUpdated = VendorNotificationModel.fromJson({
        'type': 'booking_seats_updated',
        'venueId': 'v1',
        'venueName': 'Focus Hub',
        'customerName': 'Nour',
        'roomNumber': 4,
        'reservationDate': '2026-12-16',
        'timeSlot': '17:00',
        'oldSeats': 2,
        'newSeats': 5,
      }, 'n4');
      expect(seatsUpdated.localizedTitleForLanguage('en'), 'Seats Updated');
      expect(seatsUpdated.localizedMessageForLanguage('en'), contains('from 2 to 5'));
      expect(seatsUpdated.localizedTitleForLanguage('ar'), 'تعديل مقاعد الحجز');
    });
  });
}
