import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/l10n/app_localizations.dart';

/// Notification event dispatched by Customer App upon successful room booking.
class VendorNotificationModel extends Equatable {
  final String id;
  final String venueId;
  final String venueName;
  final String customerName;
  final int roomNumber;
  final String reservationDate;
  final String timeSlot;
  final DateTime? createdAt;
  final bool isRead;
  final String type; // 'booking_created', 'booking_cancelled', 'booking_rescheduled', 'booking_seats_updated'
  final String? title;
  final String? message;
  final String? oldDate;
  final String? oldTimeSlot;
  final int? oldSeats;
  final int? newSeats;

  const VendorNotificationModel({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.customerName,
    required this.roomNumber,
    required this.reservationDate,
    required this.timeSlot,
    this.createdAt,
    this.isRead = false,
    this.type = 'booking_created',
    this.title,
    this.message,
    this.oldDate,
    this.oldTimeSlot,
    this.oldSeats,
    this.newSeats,
  });

  bool get isBookingCreated => type == 'booking_created';
  bool get isCancellation => type == 'booking_cancelled';
  bool get isRescheduled => type == 'booking_rescheduled';
  bool get isSeatsUpdated => type == 'booking_seats_updated';

  String get displayTitle {
    if (title != null && title!.isNotEmpty) return title!;
    if (isCancellation) return 'إلغاء حجز';
    if (isRescheduled) return 'تعديل موعد الحجز';
    if (isSeatsUpdated) return 'تعديل مقاعد الحجز';
    return 'حجز جديد';
  }

  String get displayMessage {
    if (message != null && message!.isNotEmpty) return message!;
    final name = customerName.isNotEmpty ? customerName : 'عميل';
    if (isCancellation) {
      return 'قام $name بإلغاء حجز غرفة رقم #$roomNumber في $venueName يوم $reservationDate الساعة $timeSlot';
    }
    if (isRescheduled) {
      return 'قام $name بنقل حجز غرفة رقم #$roomNumber إلى $reservationDate الساعة $timeSlot في $venueName';
    }
    if (isSeatsUpdated) {
      return 'قام $name بتعديل عدد مقاعد غرفة رقم #$roomNumber في $venueName';
    }
    return '$name قام بحجز غرفة رقم #$roomNumber في $venueName يوم $reservationDate الساعة $timeSlot';
  }

  /// Localized notification title resolved from structured [type].
  String localizedTitle(AppLocalizations l10n) {
    if (isCancellation) return l10n.notifBookingCancelledTitle;
    if (isRescheduled) return l10n.notifBookingRescheduledTitle;
    if (isSeatsUpdated) return l10n.notifSeatsUpdatedTitle;
    if (isBookingCreated) return l10n.notifBookingCreatedTitle;
    if (title != null && title!.trim().isNotEmpty) return title!;
    return l10n.notifBookingCreatedTitle;
  }

  /// Localized notification message resolved from structured fields.
  String localizedMessage(AppLocalizations l10n) {
    final name = customerName.trim().isNotEmpty
        ? customerName.trim()
        : l10n.defaultCustomerName;

    if (isCancellation) {
      return l10n.notifBookingCancelledMessage(
        name,
        roomNumber,
        venueName,
        reservationDate,
        timeSlot,
      );
    }
    if (isRescheduled) {
      if (oldDate != null &&
          oldDate!.isNotEmpty &&
          oldTimeSlot != null &&
          oldTimeSlot!.isNotEmpty) {
        return l10n.notifBookingRescheduledDetailMessage(
          name,
          roomNumber,
          venueName,
          reservationDate,
          timeSlot,
          oldDate!,
          oldTimeSlot!,
        );
      }
      return l10n.notifBookingRescheduledMessage(
        name,
        roomNumber,
        venueName,
        reservationDate,
        timeSlot,
      );
    }
    if (isSeatsUpdated) {
      if (oldSeats != null && newSeats != null) {
        return l10n.notifSeatsUpdatedDetailMessage(
          name,
          roomNumber,
          venueName,
          oldSeats!,
          newSeats!,
        );
      }
      return l10n.notifSeatsUpdatedMessage(name, roomNumber, venueName);
    }
    if (isBookingCreated) {
      return l10n.newBookingMessage(
        name,
        roomNumber,
        venueName,
        reservationDate,
        timeSlot,
      );
    }
    if (message != null && message!.trim().isNotEmpty) return message!;
    return l10n.newBookingMessage(
      name,
      roomNumber,
      venueName,
      reservationDate,
      timeSlot,
    );
  }

  String localizedTitleForLanguage(String languageCode) =>
      localizedTitle(_l10nForLanguage(languageCode));

  String localizedMessageForLanguage(String languageCode) =>
      localizedMessage(_l10nForLanguage(languageCode));

  static AppLocalizations _l10nForLanguage(String languageCode) {
    final normalized = languageCode == 'ar' ? 'ar' : 'en';
    return lookupAppLocalizations(Locale(normalized));
  }

  factory VendorNotificationModel.fromJson(
    Map<String, dynamic> json, [
    String? docId,
  ]) {
    DateTime? created;
    final rawTimestamp = json['createdAt'];
    if (rawTimestamp is Timestamp) {
      created = rawTimestamp.toDate();
    } else if (rawTimestamp is String) {
      created = DateTime.tryParse(rawTimestamp);
    }

    return VendorNotificationModel(
      id: docId ?? json['id'] as String? ?? '',
      venueId: json['venueId'] as String? ?? '',
      venueName: json['venueName'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      roomNumber: _asInt(json['roomNumber']),
      reservationDate: json['reservationDate'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      createdAt: created,
      isRead: json['isRead'] as bool? ?? false,
      type: json['type'] as String? ?? 'booking_created',
      title: json['title'] as String?,
      message: json['message'] as String?,
      oldDate: json['oldDate'] as String?,
      oldTimeSlot: json['oldTimeSlot'] as String?,
      oldSeats: _asOptionalInt(json['oldSeats']),
      newSeats: _asOptionalInt(json['newSeats']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'venueId': venueId,
        'venueName': venueName,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'reservationDate': reservationDate,
        'timeSlot': timeSlot,
        'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
        'isRead': isRead,
        'type': type,
        if (title != null) 'title': title,
        if (message != null) 'message': message,
        if (oldDate != null) 'oldDate': oldDate,
        if (oldTimeSlot != null) 'oldTimeSlot': oldTimeSlot,
        if (oldSeats != null) 'oldSeats': oldSeats,
        if (newSeats != null) 'newSeats': newSeats,
      };

  @override
  List<Object?> get props => [
        id,
        venueId,
        venueName,
        customerName,
        roomNumber,
        reservationDate,
        timeSlot,
        createdAt,
        isRead,
        type,
        title,
        message,
        oldDate,
        oldTimeSlot,
        oldSeats,
        newSeats,
      ];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 1;
  return 1;
}

int? _asOptionalInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
