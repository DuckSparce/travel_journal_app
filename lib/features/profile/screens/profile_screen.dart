import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/core/widgets/stat_card.dart';
import 'package:travel_journal/features/auth/repositories/auth_repository.dart';
import 'package:travel_journal/features/auth/screens/login_screen.dart';
import 'package:travel_journal/features/profile/widgets/settings_tile.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';

class ProfileScreen extends StatelessWidget {
  ProfileScreen({super.key});
  static const String routeName = '/profile';

  final AuthRepository _authRepository = AuthRepository();

  Future<void> _logout(BuildContext context) async {
    try {
      context.read<TripProvider>().stopListening();
      await _authRepository.signOut();

      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Помилка виходу: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getInitials(String? displayName) {
    if (displayName == null || displayName.isEmpty) {
      return '?';
    }
    final parts = displayName.split(' ').where((p) => p.isNotEmpty);
    if (parts.isEmpty) {
      return '?';
    }
    String initials = parts.first[0].toUpperCase();
    if (parts.length > 1) {
      initials += parts.last[0].toUpperCase();
    }
    return initials;
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    final String displayName = user?.displayName ?? 'Користувач';
    final String email = user?.email ?? 'Email не вказано';
    final String initials = _getInitials(user?.displayName);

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
        title: const Text('Профіль'),
      ),
      
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 20.0,
            ),
            child: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.primaryPurpleLight,
                        child: Text(
                          initials,
                          style: const TextStyle(
                            fontSize: 40,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      Text(
                        displayName,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineLarge?.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),

                      Text(
                        email,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: StatCard(
                        value: tripProvider.trips.length.toString(),
                        label: 'Подорожей',
                        color: AppColors.accentYellowLight.withAlpha(178),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        value: tripProvider.totalPlaces.toString(),
                        label: 'Чекпойнтів',
                        color: AppColors.accentYellowLight.withAlpha(178),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        // Загальна кількість фото
                        value: tripProvider.totalPhotos.toString(),
                        label: 'Фото',
                        color: AppColors.accentYellowLight.withAlpha(178),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Налаштування',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineLarge?.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 16),
                    SettingsTile(
                      icon: Icons.notifications_outlined,
                      title: 'Сповіщення',
                      subtitle: 'Push, Email сповіщення',
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                    SettingsTile(
                      icon: Icons.info_outline,
                      title: 'Про додаток',
                      subtitle: 'Версія 1.0.0',
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                    onPressed: () {
                      FirebaseCrashlytics.instance.crash();
                    },
                    child: const Text(
                      'Test Crash',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _logout(context),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.white,
                      side: BorderSide(color: Colors.grey.shade300),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                    ),
                    child: const Text(
                      'Вийти з акаунту',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
