import 'package:equatable/equatable.dart';

/// Model representing a room reservation stored in Firestore `reservations` collection.
class ReservationModel extends Equatable {
  final String id;
  final String venueId;
  final String venueName;
  final String customerId;
  final String customerName;
  final int roomNumber;
  final int seatsCount; // 1 to 6 max
  final String reservationDate; // YYYY-MM-DD
  final String timeSlot; // One of the 5 fixed daily slots
  final String status; // 'confirmed' or 'cancelled'

  const ReservationModel({
    required this.id,
    required this.venueId,
    required this.venueName,
    required this.customerId,
    this.customerName = '',
    required this.roomNumber,
    required this.seatsCount,
    required this.reservationDate,
    required this.timeSlot,
    this.status = 'confirmed',
  });

  bool get isCancelled => status == 'cancelled';

  String get displayCustomer =>
      customerName.trim().isNotEmpty ? customerName.trim() : customerId;

  ReservationModel copyWith({String? customerName}) {
    return ReservationModel(
      id: id,
      venueId: venueId,
      venueName: venueName,
      customerId: customerId,
      customerName: customerName ?? this.customerName,
      roomNumber: roomNumber,
      seatsCount: seatsCount,
      reservationDate: reservationDate,
      timeSlot: timeSlot,
      status: status,
    );
  }

  String get uniqueSlotLockId =>
      '${venueId}_room${roomNumber}_${reservationDate}_$timeSlot';

  factory ReservationModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    return ReservationModel(
      id: docId ?? json['id'] as String? ?? '',
      venueId: json['venueId'] as String? ?? '',
      venueName: json['venueName'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      customerName: json['customerName'] as String? ?? '',
      roomNumber: _asInt(json['roomNumber']),
      seatsCount: _asInt(json['seatsCount']),
      reservationDate:
          json['date'] as String? ?? json['reservationDate'] as String? ?? '',
      timeSlot: json['timeSlot'] as String? ?? '',
      status: json['status'] as String? ?? 'confirmed',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'venueId': venueId,
        'venueName': venueName,
        'customerId': customerId,
        'customerName': customerName,
        'roomNumber': roomNumber,
        'seatsCount': seatsCount,
        'reservationDate': reservationDate,
        'timeSlot': timeSlot,
        'status': status,
      };

  @override
  List<Object?> get props => [
        id,
        venueId,
        venueName,
        customerId,
        customerName,
        roomNumber,
        seatsCount,
        reservationDate,
        timeSlot,
        status,
      ];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 1;
  return 1;
}
