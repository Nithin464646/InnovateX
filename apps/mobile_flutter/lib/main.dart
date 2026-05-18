import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safeguard_mobile/core/theme/app_theme.dart';
import 'package:safeguard_mobile/features/onboarding/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print('SafeGuard: App starting...');
  
  runApp(
    const ProviderScope(
      child: SafeGuardApp(),
    ),
  );
  print('SafeGuard: App running!');
}

class SafeGuardApp extends StatelessWidget {
  const SafeGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    print('SafeGuard: Building MaterialApp...');
    return MaterialApp(
      title: 'SafeGuard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
