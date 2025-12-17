import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:travel_journal/firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_journal/app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Supabase.initialize(
    url: 'https://ygzseekuwtzauyhlscpm.supabase.co', 
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InlnenNlZWt1d3R6YXV5aGxzY3BtIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ3ODI4NDAsImV4cCI6MjA4MDM1ODg0MH0.9Mcs_gp49mzXGIrUusvFwB4aMBQbDipLUm9Zv7LX7RU',
  );

  runApp(const App());
}
