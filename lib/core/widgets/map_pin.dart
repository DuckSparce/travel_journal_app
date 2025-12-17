import 'package:flutter/material.dart';
import 'package:travel_journal/core/theme/app_theme.dart';

class MapPin extends StatelessWidget {
  final String? photoUrl;
  final VoidCallback? onTap;
  final double size;
  final bool isSelected;

  const MapPin({
    super.key,
    this.photoUrl,
    this.onTap,
    this.size = 65.0,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final double innerCircleSize = size * 0.55;
    final double topPosition = size * 0.1;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(
            Icons.location_on,
            size: size,
            color: AppColors.primaryPurpleDark,
          ),
          // inner content
          Positioned(
            top: topPosition,
            child: Container(
              width: innerCircleSize,
              height: innerCircleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryPurpleDark,
                border: Border.all(
                  color: AppColors.primaryPurpleDark,
                  width: 2,
                ),
                image: (photoUrl != null && photoUrl!.isNotEmpty)
                    ? DecorationImage(
                        image: NetworkImage(photoUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: (photoUrl == null || photoUrl!.isEmpty)
                  ? const Center(
                      child: Icon(Icons.circle, size: 12, color: Colors.white),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
