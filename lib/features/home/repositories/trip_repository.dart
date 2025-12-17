import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_journal/core/utils/app_exception.dart';

class TripRepository {
  final CollectionReference _tripsCollection = FirebaseFirestore.instance
      .collection('trips');

  final _supabase = Supabase.instance.client;

  Future<void> addTrip(Trip trip) async {
    try {
      await _tripsCollection.add(trip.toFirestore());
    } catch (e) {
      debugPrint('Firestore Error: $e');
      throw AppException('Не вдалося створити подорож. Перевірте інтернет.');
    }
  }

  // realtime
  Stream<List<Trip>> getTripsStream(String userId) {
    debugPrint('TripRepository: Creating stream for user $userId');
    return _tripsCollection.where('userId', isEqualTo: userId).snapshots().map((
      snapshot,
    ) {
      debugPrint(
        'TripRepository: Snapshot received with ${snapshot.docs.length} documents',
      );
      final trips = snapshot.docs.map((doc) {
        return Trip.fromFirestore(doc);
      }).toList();

      trips.sort((a, b) => b.startDate.compareTo(a.startDate));

      return trips;
    });
  }

  Future<void> updateTrip(Trip trip) async {
    if (trip.id == null) return;
    try {
      await _tripsCollection.doc(trip.id).update(trip.toFirestore());
    } catch (e) {
      debugPrint('Firestore Update Error: $e');
      throw AppException('Не вдалося оновити дані.');
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      await _tripsCollection.doc(tripId).delete();
    } catch (e) {
      throw AppException('Не вдалося видалити подорож.');
    }
  }

  Future<String> uploadImage(String path, String userId) async {
    try {
      final file = File(path);
      final fileExt = path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = '$userId/$fileName';

      await _supabase.storage
          .from('trip_images')
          .upload(
            filePath,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      final String publicUrl = _supabase.storage
          .from('trip_images')
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      debugPrint('Storage Error: $e');
      throw AppException('Не вдалося завантажити фото. Спробуйте ще раз. Можливо, це помилка сервера.');
    }
  }

  Future<void> deleteImage(String imageUrl) async {
    try {      
      if (!imageUrl.contains('trip_images/')){
        throw Exception('Invalid image URL: $imageUrl');
      }
      
      final filePath = imageUrl.split('trip_images/').last;
      debugPrint('TripRepository: Deleting image at path: $filePath');
      
      await _supabase.storage.from('trip_images').remove([filePath]);
    } catch (e) {
      debugPrint('Error deleting image from Supabase: $e');
    }
  }
}
