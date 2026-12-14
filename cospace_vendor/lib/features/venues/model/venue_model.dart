import 'package:equatable/equatable.dart';
import 'package:cospace_vendor/core/constants/app_constants.dart';

/// A co-working space venue stored in the `venues` Firestore collection.
class VenueModel extends Equatable {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final String imageUrl;
  final int roomsCount;
  final int seatsPerRoom;
  final double lat;
  final double lng;

  const VenueModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.imageUrl,
    required this.roomsCount,
    this.seatsPerRoom = AppConstants.maxSeatsPerRoom,
    required this.lat,
    required this.lng,
  });

  factory VenueModel.fromJson(Map<String, dynamic> json, [String? docId]) {
    return VenueModel(
      id: docId ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      roomsCount: _asInt(json['roomsCount']),
      seatsPerRoom: _asClampedSeats(json['seatsPerRoom']),
      lat: _asDouble(json['lat']),
      lng: _asDouble(json['lng']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'roomsCount': roomsCount,
        'seatsPerRoom': seatsPerRoom,
        'lat': lat,
        'lng': lng,
      };

  String get coordinatesLabel =>
      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        categoryId,
        imageUrl,
        roomsCount,
        seatsPerRoom,
        lat,
        lng,
      ];
}

int _asClampedSeats(dynamic value) {
  if (value == null) return AppConstants.maxSeatsPerRoom;
  final int parsed;
  if (value is int) {
    parsed = value;
  } else if (value is num) {
    parsed = value.toInt();
  } else if (value is String) {
    parsed = int.tryParse(value) ?? AppConstants.maxSeatsPerRoom;
  } else {
    parsed = AppConstants.maxSeatsPerRoom;
  }
  return parsed.clamp(
    AppConstants.minSeatsPerRoom,
    AppConstants.maxSeatsPerRoom,
  );
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 1;
  return 1;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}
