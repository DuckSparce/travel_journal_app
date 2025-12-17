import 'package:travel_journal/core/widgets/map_pin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/features/home/models/checkpoint.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/screens/add_edit_checkpoint_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  static const String routeName = '/map';

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  String? _selectedTripId;
  static const LatLng _defaultCenter = LatLng(49.8397, 24.0297);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primaryPurpleLight,
                AppColors.primaryPurpleDark,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
        title: const Text('Карта подорожей'),
      ),
      body: Consumer<TripProvider>(
        builder: (context, provider, child) {
          final List<Trip> tripsDisplay = _selectedTripId == null
              ? provider.trips
              : provider.trips.where((t) => t.id == _selectedTripId).toList();

          final markers = _buildMarkers(context, tripsDisplay);
          final polylines = _buildPolylines(tripsDisplay);

          LatLng startCenter = _defaultCenter;
          if (tripsDisplay.isNotEmpty &&
              tripsDisplay.first.checkpoints.isNotEmpty &&
              tripsDisplay.first.checkpoints.first.coordinates != null) {
            final firstPoint = tripsDisplay.first.checkpoints.first;
            startCenter = LatLng(
              firstPoint.coordinates!.latitude,
              firstPoint.coordinates!.longitude,
            );
          }

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: startCenter,
                  initialZoom: 12.0,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.all,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.travel_journal',
                  ),
                  PolylineLayer(polylines: polylines),
                  MarkerLayer(markers: markers, rotate: true),
                ],
              ),

              Positioned(
                top: 16,
                left: 16,
                right: 80,
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedTripId,
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down),
                      hint: const Text('Всі подорожі'),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'Всі подорожі',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        ...provider.trips.map((trip) {
                          return DropdownMenuItem<String>(
                            value: trip.id,
                            child: Text(
                              trip.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }),
                      ],
                      onChanged: (String? newValue) {
                        setState(() {
                          _selectedTripId = newValue;
                        });
                      },
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(25),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      Icons.explore,
                      color: AppColors.primaryPurpleDark,
                    ),
                    onPressed: () {
                      _mapController.rotate(0);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Polyline> _buildPolylines(List<Trip> trips) {
    List<Polyline> lines = [];

    for (var trip in trips) {
      final points = trip.checkpoints
          .where((cp) => cp.coordinates != null)
          .map(
            (cp) => LatLng(cp.coordinates!.latitude, cp.coordinates!.longitude),
          )
          .toList();

      if (points.length > 1) {
        for (int i = 0; i < points.length - 1; i++) {
          final start = points[i];
          final end = points[i + 1];
          final curvedPoints = _getBezierCurve(start, end);

          lines.add(
            Polyline(
              points: curvedPoints,
              strokeWidth: 4.0,
              color: AppColors.primaryPurpleDark.withAlpha(179),
              pattern: StrokePattern.dashed(segments: [10, 10]),
            ),
          );
        }
      }
    }
    return lines;
  }

  List<LatLng> _getBezierCurve(LatLng start, LatLng end) {
    final List<LatLng> curvePoints = [];
    double curveFactor = 0.2;
    LatLng control = LatLng(
      (start.latitude + end.latitude) / 2 -
          (end.longitude - start.longitude) * curveFactor,
      (start.longitude + end.longitude) / 2 +
          (end.latitude - start.latitude) * curveFactor,
    );

    for (double t = 0; t <= 1.05; t += 0.05) {
      double lat =
          (1 - t) * (1 - t) * start.latitude +
          2 * (1 - t) * t * control.latitude +
          t * t * end.latitude;
      double lng =
          (1 - t) * (1 - t) * start.longitude +
          2 * (1 - t) * t * control.longitude +
          t * t * end.longitude;
      curvePoints.add(LatLng(lat, lng));
    }
    return curvePoints;
  }

  List<Marker> _buildMarkers(BuildContext context, List<Trip> trips) {
    List<Marker> markers = [];

    for (var trip in trips) {
      for (var cp in trip.checkpoints) {
        if (cp.coordinates != null) {
          markers.add(
            Marker(
              point: LatLng(
                cp.coordinates!.latitude,
                cp.coordinates!.longitude,
              ),
              width: 65,
              height: 65,
              alignment: Alignment.topCenter,
              child: MapPin(
                photoUrl: cp.photos.isNotEmpty ? cp.photos.first : null,
                onTap: () async {
                  await _editCheckpointFromMap(context, trip, cp);
                },
              ),
            ),
          );
        }
      }
    }
    return markers;
  }

  Future<void> _editCheckpointFromMap(
    BuildContext context,
    Trip trip,
    Checkpoint cp,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddEditCheckpointScreen(tripId: trip.id!, checkpoint: cp),
      ),
    );

    if (result != null) {
      final provider = context.read<TripProvider>();
      List<Checkpoint> updatedCheckpoints = List.from(trip.checkpoints);

      final index = updatedCheckpoints.indexWhere(
        (c) =>
            (c.id != null && c.id == cp.id) ||
            (c.datetime == cp.datetime && c.title == cp.title),
      );

      if (index != -1) {
        if (result == 'delete') {
          updatedCheckpoints.removeAt(index);
        } else if (result is Checkpoint) {
          updatedCheckpoints[index] = result;
        }

        final updatedTrip = Trip(
          id: trip.id,
          userId: trip.userId,
          title: trip.title,
          startDate: trip.startDate,
          endDate: trip.endDate,
          description: trip.description,
          tags: trip.tags,
          checkpoints: updatedCheckpoints,
        );

        provider.updateTrip(updatedTrip);
      }
    }
  }
}
