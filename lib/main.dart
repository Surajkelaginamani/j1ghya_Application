import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // This is the file you just generated!
import 'features/auth/login_screen.dart';

void main() async {
  // 1. We must ensure Flutter is ready before calling Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase using the generated options
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseFirestore.instance.settings = const Settings(
    // Enable local persistence so writes can succeed on flaky networks
    persistenceEnabled: true,
    webExperimentalForceLongPolling: true,
  );

  // 3. Run the app
  runApp(const MealMitraApp());
}

class MealMitraApp extends StatelessWidget {
  const MealMitraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MealMitra',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Let's use a nice food-themed orange for the base!
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
