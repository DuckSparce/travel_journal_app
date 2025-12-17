import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/screens/home_screen.dart';
import 'package:travel_journal/features/map/screens/map_screen.dart';
import 'package:travel_journal/features/profile/screens/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});
  static const String routeName = '/main';

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _screens = <Widget>[
    const HomeScreen(),
    const MapScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Start listening to trips when the main navigation loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripProvider>().startListeningToTrips();
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),

      bottomNavigationBar: Container(
        // Shadow
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(blurRadius: 20, color: Colors.black.withAlpha(26)),
          ],
        ),

        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 15.0,
              vertical: 8.0,
            ),
            // Pill
            child: GNav(
              tabBackgroundColor: AppColors.primaryPurpleLight,
              activeColor: AppColors.white,
              color: AppColors.secondaryText,
              gap: 8,
              padding: const EdgeInsets.all(16),

              tabs: const [
                GButton(icon: Icons.home_filled, text: 'Головна'),
                GButton(icon: Icons.map_outlined, text: 'Карта'),
                GButton(icon: Icons.person_outline, text: 'Профіль'),
              ],

              // State
              selectedIndex: _selectedIndex,
              onTabChange: _onItemTapped,
            ),
          ),
        ),
      ),
    );
  }
}
