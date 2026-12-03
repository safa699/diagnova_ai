
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Supabase initialization
  await Supabase.initialize(
    url: 'https://wxnvctmekjufdqorishh.supabase.co',
    publishableKey: 'sb_publishable_wHjyrKEgKX80RYDjdA24Yw_eRCqaB-F',
  );

  runApp(const DiagnovaApp());
}

class DiagnovaApp extends StatelessWidget {
  const DiagnovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Diagnova AI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F9FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF087E8B),
        ),
      ),
      home: SplashScreen(
        nextScreen: const LoginScreen(),
      ),
    );
  }
}
