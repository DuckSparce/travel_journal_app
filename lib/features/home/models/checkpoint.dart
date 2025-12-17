import 'package:cloud_firestore/cloud_firestore.dart';

class Checkpoint {
  final String? id;
  final String tripId;
  final String title;
  final String note;
  final DateTime datetime;
  final GeoPoint? coordinates;
  final List<String> photos;

  Checkpoint({
    this.id,
    required this.tripId,
    required this.title,
    this.note = '',
    DateTime? datetime,
    this.coordinates,
    this.photos = const [],
  }) : datetime = datetime ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tripId': tripId,
      'title': title,
      'note': note,
      'datetime': Timestamp.fromDate(datetime),
      'coordinates': coordinates,
      'photos': photos,
    };
  }

  factory Checkpoint.fromMap(Map<String, dynamic> map) {
    return Checkpoint(
      id: map['id'],
      tripId: map['tripId'] ?? '',
      title: map['title'] ?? '',
      note: map['note'] ?? '',
      datetime: (map['datetime'] ?? Timestamp.fromDate(DateTime.now()))
          .toDate(),
      coordinates: map['coordinates'], // Automatically handles GeoPoint
      photos: List<String>.from(map['photos'] ?? []),
    );
  }
}
