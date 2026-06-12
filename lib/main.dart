import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; 
import 'core/providers/user_provider.dart';
import 'features/auth/auth_gate.dart';
import 'core/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/onboarding/onboarding_screen.dart';

void main() async {
  // 1. Ensure Flutter binding is initialized before making native calls
  WidgetsFlutterBinding.ensureInitialized();
  
  // 2. Boot up Firebase using the generated secure options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final showHome = prefs.getBool('showHome') ?? false;

  await NotificationService.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: TutorMarketplaceApp(showHome: showHome),
    ),
  );
}

class TutorMarketplaceApp extends StatelessWidget {
  final bool showHome;
  const TutorMarketplaceApp({super.key, required this.showHome});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tutor Marketplace',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: showHome ? const AuthGate() : const OnboardingScreen(), // 👈 Back to the Auth Traffic Cop!
    );
  }
}