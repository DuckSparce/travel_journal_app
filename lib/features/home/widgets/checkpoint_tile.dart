import 'package:flutter/material.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/features/home/models/checkpoint.dart';

class CheckpointTile extends StatelessWidget {
  final Checkpoint checkpoint;
  final int index;
  final VoidCallback? onTap;

  const CheckpointTile({
    super.key,
    required this.checkpoint,
    required this.index,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      key: ValueKey(checkpoint),
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.lightGray,
              borderRadius: BorderRadius.circular(12),
              image: checkpoint.photos.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(checkpoint.photos.first),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: checkpoint.photos.isEmpty
                ? const Icon(Icons.location_on, color: AppColors.secondaryText)
                : null,
          ),
          title: Text(
            checkpoint.title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (checkpoint.note.isNotEmpty)
                Text(
                  checkpoint.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(
                    Icons.photo_library_outlined,
                    size: 14,
                    color: AppColors.secondaryText,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${checkpoint.photos.length} фото',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ],
          ),
          trailing: const Icon(Icons.drag_handle, color: AppColors.lightGray),
        ),
      ),
    );
  }
}
