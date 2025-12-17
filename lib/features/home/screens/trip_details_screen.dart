import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/primary_button.dart';
import 'package:travel_journal/core/widgets/tag_chip.dart';
import 'package:travel_journal/features/home/models/trip.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/screens/add_edit_trip_screen.dart';
import 'package:travel_journal/features/home/screens/add_edit_checkpoint_screen.dart';
import 'package:travel_journal/features/home/models/checkpoint.dart';
import 'package:travel_journal/features/home/widgets/checkpoint_tile.dart';
import 'package:travel_journal/core/utils/view_utils.dart';
import 'package:travel_journal/core/utils/app_exception.dart';

class TripDetailsScreen extends StatelessWidget {
  final Trip trip;

  const TripDetailsScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    return Consumer<TripProvider>(
      builder: (context, provider, child) {
        final currentTrip = provider.trips.firstWhere(
          (t) => t.id == trip.id,
          orElse: () => trip,
        );

        void onReorder(int oldIndex, int newIndex) {
          if (oldIndex < newIndex) {
            newIndex -= 1;
          }

          final newCheckpoints = List<Checkpoint>.from(currentTrip.checkpoints);

          final item = newCheckpoints.removeAt(oldIndex);
          newCheckpoints.insert(newIndex, item);

          final updatedTrip = Trip(
            id: currentTrip.id,
            userId: currentTrip.userId,
            title: currentTrip.title,
            startDate: currentTrip.startDate,
            endDate: currentTrip.endDate,
            description: currentTrip.description,
            tags: currentTrip.tags,
            checkpoints: newCheckpoints, // new order
          );

          provider.updateTrip(updatedTrip);
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'delete') {
                    _confirmDelete(context, currentTrip);
                  } else if (value == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            AddEditTripScreen(trip: currentTrip),
                      ),
                    );
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: AppColors.primaryText),
                        SizedBox(width: 8),
                        Text('Редагувати'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Видалити', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  children: [
                    SizedBox(
                      height: 300,
                      width: double.infinity,
                      child: currentTrip.mainPhoto.isNotEmpty
                          ? Image.network(
                              currentTrip.mainPhoto,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.accentYellowLight,
                                    AppColors.accentYellowDark,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported_outlined,
                                  color: AppColors.textOnCards,
                                  size: 80,
                                ),
                              ),
                            ),
                    ),
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.black.withAlpha(150),
                              Colors.transparent,
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Text(
                        currentTrip.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                Transform.translate(
                  offset: const Offset(0, -20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24.0),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(30),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Key Stats
                        Row(
                          children: [
                            _buildDetailStat(
                              Icons.calendar_today,
                              currentTrip.dateRangeText,
                            ),
                            const Spacer(),
                            _buildDetailStat(
                              Icons.location_on,
                              currentTrip.locationInfo,
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Опис',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentTrip.description.isEmpty
                              ? 'Опис відсутній'
                              : currentTrip.description,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.secondaryText,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),

                        const Text(
                          'Теги',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: currentTrip.tags
                              .map((tag) => TagChip(label: tag))
                              .toList(),
                        ),

                        const SizedBox(height: 32),
                        PrimaryButton(
                          text: 'Додати чекпойнт',
                          icon: Icons.add_location_alt_outlined,
                          onPressed: () async {
                            final Checkpoint? newCheckpoint =
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AddEditCheckpointScreen(
                                          tripId: currentTrip.id!,
                                        ),
                                  ),
                                );

                            if (newCheckpoint != null) {
                              final updatedCheckpoints = List<Checkpoint>.from(
                                currentTrip.checkpoints,
                              );
                              updatedCheckpoints.add(newCheckpoint);

                              final updatedTrip = Trip(
                                id: currentTrip.id,
                                userId: currentTrip.userId,
                                title: currentTrip.title,
                                startDate: currentTrip.startDate,
                                endDate: currentTrip.endDate,
                                description: currentTrip.description,
                                tags: currentTrip.tags,
                                checkpoints:
                                    updatedCheckpoints,
                              );

                              if (context.mounted) {
                                context.read<TripProvider>().updateTrip(
                                  updatedTrip,
                                );
                              }
                            }
                          },
                        ),

                        SizedBox(height: 32),

                        if (currentTrip.checkpoints.isNotEmpty) ...[
                          const Text(
                            'Маршрут',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 16),

                          ReorderableListView.builder(
                            shrinkWrap: true,
                            physics:
                                const NeverScrollableScrollPhysics(),
                            itemCount: currentTrip.checkpoints.length,
                            onReorder: onReorder,
                            proxyDecorator: (child, index, animation) {
                              return AnimatedBuilder(
                                animation: animation,
                                builder: (BuildContext context, Widget? child) {
                                  return Material(
                                    elevation: 8,
                                    color: Colors.transparent,
                                    shadowColor: Colors.black.withAlpha(51),
                                    borderRadius: BorderRadius.circular(
                                      16,
                                    ),
                                    child: child,
                                  );
                                },
                                child: child,
                              );
                            },
                            itemBuilder: (context, index) {
                              final checkpoint = currentTrip.checkpoints[index];
                              return CheckpointTile(
                                key: ValueKey(checkpoint),
                                checkpoint: checkpoint,
                                index: index,
                                onTap: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => AddEditCheckpointScreen(
                                        tripId: currentTrip.id!,
                                        checkpoint:
                                            checkpoint,
                                      ),
                                    ),
                                  );

                                  if (result != null) {
                                    final updatedCheckpoints =
                                        List<Checkpoint>.from(
                                          currentTrip.checkpoints,
                                        );

                                    if (result == 'delete') {
                                      updatedCheckpoints.removeAt(index);
                                    } else if (result is Checkpoint) {
                                      updatedCheckpoints[index] = result;
                                    }

                                    final updatedTrip = Trip(
                                      id: currentTrip.id,
                                      userId: currentTrip.userId,
                                      title: currentTrip.title,
                                      startDate: currentTrip.startDate,
                                      endDate: currentTrip.endDate,
                                      description: currentTrip.description,
                                      tags: currentTrip.tags,
                                      checkpoints: updatedCheckpoints,
                                    );

                                    if (context.mounted) {
                                      context.read<TripProvider>().updateTrip(
                                        updatedTrip,
                                      );
                                    }
                                  }
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 40),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, Trip tripToDelete) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Видалити подорож?'),
        content: const Text('Цю дію неможливо скасувати.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              try {
                if (tripToDelete.id != null) {
                  await context.read<TripProvider>().deleteTrip(tripToDelete.id!);
                }
                if (context.mounted) {
                   Navigator.pop(context); // Close details
                   ViewUtils.showSnackBar(context, 'Подорож видалено', isError: false);
                }
              } on AppException catch (e) {
                if (context.mounted) ViewUtils.showSnackBar(context, e.message);
              }
            },
            child: const Text('Видалити', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailStat(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryPurpleDark, size: 20),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
