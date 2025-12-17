import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:travel_journal/app/auth_gate.dart';
import 'package:travel_journal/core/theme/app_theme.dart';
import 'package:travel_journal/features/auth/screens/login_screen.dart';
import 'package:travel_journal/features/auth/screens/register_screen.dart';
import 'package:travel_journal/features/home/providers/trip_provider.dart';
import 'package:travel_journal/features/home/screens/home_screen.dart';
import 'package:travel_journal/features/map/screens/map_screen.dart';
import 'package:travel_journal/features/navigation/screens/main_navigation_screen.dart';
import 'package:travel_journal/features/profile/screens/profile_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Travel Journal',
        theme: appTheme,
        home: const AuthGate(),
        routes: {
          LoginScreen.routeName: (context) => const LoginScreen(),
          RegisterScreen.routeName: (context) => const RegisterScreen(),
          MainNavigationScreen.routeName: (context) => const MainNavigationScreen(),
          HomeScreen.routeName: (context) => const HomeScreen(),
          ProfileScreen.routeName: (context) => ProfileScreen(),
          MapScreen.routeName: (context) => const MapScreen(),
        },
      ),
    );
  }
}