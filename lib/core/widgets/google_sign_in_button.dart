import 'package:flutter/material.dart';
import 'package:travel_journal/core/constants/app_strings.dart';
import 'package:travel_journal/core/theme/app_theme.dart';

class GoogleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;

  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? () {} : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.white,
          side: BorderSide(color: Colors.grey.shade300),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
        icon: isLoading
            ? Container(
                // Show a spinner
                width: 24,
                height: 24,
                padding: const EdgeInsets.all(2.0),
                child: const CircularProgressIndicator(
                  color: AppColors.primaryPurpleDark,
                  strokeWidth: 3,
                ),
              )
            : Image.asset(
                'assets/icons/google_logo.png',
                height: 24,
                width: 24,
              ),
        label: Text(
          isLoading ? 'Завантаження...' : AppStrings.signInWithGoogle,
          style: const TextStyle(
            color: AppColors.primaryText,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
