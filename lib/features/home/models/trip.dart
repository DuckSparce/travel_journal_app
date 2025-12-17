import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:travel_journal/features/home/models/checkpoint.dart';

class Trip {
  final String? id;
  final String userId;
  final String title;
  final DateTime startDate;
  final DateTime endDate;
  final String description;
  final List<String> tags;
  final List<Checkpoint> checkpoints;

  const Trip({
    this.id,
    required this.userId,
    required this.title,
    required this.startDate,
    required this.endDate,
    required this.description,
    required this.tags,
    this.checkpoints = const [],
  });

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'description': description,
      'tags': tags,
      'checkpoints': checkpoints.map((c) => c.toMap()).toList(),
    };
  }

  factory Trip.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Trip(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      startDate: (data['startDate'] as Timestamp).toDate(),
      endDate: (data['endDate'] as Timestamp).toDate(),
      description: data['description'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      checkpoints: (data['checkpoints'] as List<dynamic>? ?? [])
          .map((item) => Checkpoint.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  // converter for UI
  String get dateRangeText {
    return '${startDate.day}/${startDate.month}/${startDate.year} - ${endDate.day}/${endDate.month}/${endDate.year}';
  }

  String get locationInfo {
    return '${checkpoints.length} чекпойнтів';
  }

  String get mainPhoto {
    if (checkpoints.isNotEmpty && checkpoints.first.photos.isNotEmpty) {
      return checkpoints.first.photos.first;
    }
    return '';
  }
}
