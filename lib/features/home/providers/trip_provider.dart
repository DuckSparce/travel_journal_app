import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'package:travel_journal/features/home/repositories/trip_repository.dart';

class TripProvider extends ChangeNotifier {
  final TripRepository _repository = TripRepository();

  List<Trip> _trips = [];
  bool _isLoading = false;
  
  StreamSubscription<List<Trip>>? _tripSubscription;
  
  bool _ignoreStreamUpdates = false;
  Timer? _debounceTimer;

  List<Trip> get trips => _trips;
  bool get isLoading => _isLoading;

  Future<void> startListeningToTrips() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _trips = [];
      _isLoading = false;
      notifyListeners();
      return;
    }

    if (_tripSubscription != null) return;

    _isLoading = true;
    notifyListeners();

    debugPrint('TripProvider: Subscribe for updates for ${user.uid}...');

    _tripSubscription = _repository.getTripsStream(user.uid).listen(
      (updatedTrips) {
        if (_ignoreStreamUpdates) {
          debugPrint('TripProvider: Updates from database ignored (Optimistic UI)');
          return;
        }

        debugPrint('TripProvider: Received update! Count: ${updatedTrips.length}');
        _trips = updatedTrips;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('TripProvider Error: $error');
        _isLoading = false;
        notifyListeners();
      },
      cancelOnError: false,
    );
  }

  Future<void> updateTrip(Trip updatedTrip) async {
    try {
      final index = _trips.indexWhere((t) => t.id == updatedTrip.id);
      if (index != -1) {
        _trips[index] = updatedTrip;
        notifyListeners(); // immediate UI update
      }

      // wait for 2 seconds for smooth UX
      _ignoreStreamUpdates = true;
      _debounceTimer?.cancel();
      
      await _repository.updateTrip(updatedTrip);

      _debounceTimer = Timer(const Duration(seconds: 2), () {
        _ignoreStreamUpdates = false;
        debugPrint('TripProvider: Synchronization with database resumed');
      });

    } catch (e) {
      debugPrint('Error updating trip: $e');
      _ignoreStreamUpdates = false;

      rethrow;
    }
  }

  Future<void> deleteTrip(String tripId) async {
    try {
      await _repository.deleteTrip(tripId);
    } catch (e) {
      debugPrint('Error deleting trip: $e');
    }
  }

  List<String> get allUserTags {
    final Set<String> tags = {};
    for (var trip in _trips) {
      tags.addAll(trip.tags);
    }
    
    final list = tags.toList();
    list.sort();
    return list;
  }

  int get totalPhotos {
    int count = 0;
    for (var trip in _trips) {
      for (var checkpoint in trip.checkpoints) {
        count += checkpoint.photos.length;
      }
    }
    return count;
  }

  int get totalPlaces {
    int count = 0;
    for (var trip in _trips) {
      count += trip.checkpoints.length;
    }
    return count;
  }

  void stopListening() {
    _tripSubscription?.cancel();
    _tripSubscription = null;
    _trips = [];
    _debounceTimer?.cancel();
    _ignoreStreamUpdates = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _tripSubscription?.cancel();
    _debounceTimer?.cancel();
    super.dispose();
  }
}