import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferencias = SharedPreferencesAsync();
  final tutorialVisto = await preferencias.getBool('tutorial_visto') ?? false;

  runApp(PresupuestoIA(tutorialVisto: tutorialVisto));
}

class PresupuestoIA extends StatelessWidget {
  final bool tutorialVisto;

  const PresupuestoIA({
    super.key,
    required this.tutorialVisto,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PresupuestoIA',
      theme: AppTheme.lightTheme,
      home: tutorialVisto
          ? const HomeScreen()
          : const OnboardingScreen(),
    );
  }
}
