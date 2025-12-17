import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:travel_journal/app/app.dart';
import 'package:travel_journal/core/env/env.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // EXTRA CONFIGS FOR PROD ENVIRONMENT ...

  await Firebase.initializeApp();
  await Supabase.initialize(
    url: Env.supabaseUrl, 
    anonKey: Env.supabaseKey,
  );

  runApp(const App());
}